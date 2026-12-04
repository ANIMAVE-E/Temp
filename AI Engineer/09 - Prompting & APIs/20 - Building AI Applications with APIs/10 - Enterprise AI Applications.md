# Enterprise AI Applications

*AI Engineer › Prompting & APIs › Building AI Applications with APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/enterprise-ai-applications

The previous lesson covered AI automation systems that turn events into actions. This lesson closes the module with enterprise AI applications. It covers what changes when a chatbot RAG system or automation built for a demo has to serve thousands of employees or customers inside a large company.

![An AI feature deployed inside a large organization given security access control and scale by becoming an enterprise AI application resulting in a reliable AI capability usable across the whole organization](../images/enterprise-ai-applications/1785916279210-963729458.png)

*This is exactly what an enterprise AI application is: an AI feature built with the security access control and scale a large organization actually needs.*

---

## 1. Introduction

### 1.1 What is it?

An enterprise AI application is an AI feature that runs inside a company's real systems for many users. On top of the model call it needs single sign on so users log in with their company account. It needs permissions so each person only sees data they are allowed to see. It also needs data protection audit logs cost control per team reliability targets and approval from security and legal teams.

Most of the work is not the prompt. It is the identity permissions data handling and operations around the model call. That is the part this lesson focuses on.

### 1.2 Why does it exist?

A prototype answers questions from a folder of PDFs for one developer. In a company the same folder holds salary bands customer contracts and board notes that most employees must never see. Regulators auditors and enterprise customers also ask hard questions. Where does our data go? Is it used to train the provider's model? Who asked what and when? Enterprise AI applications exist to answer these questions with real controls rather than promises.

### 1.3 Why should you learn it?

Every application type in this module whether chatbots document Q and A RAG systems agents or automations has to pass these checks before a real company will deploy it. Many AI engineering jobs in India are at IT services firms banks and large product companies that build exactly these internal assistants. Knowing permission aware retrieval PII handling and auditability is what makes your prototype shippable.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a hospital library. Any visitor can read the health awareness posters. Doctors can read case files of their own patients. Only the billing office can see payment records. If you put a helpful librarian at the front desk the librarian must check your ID before fetching anything. An enterprise AI assistant is that librarian. Being helpful is easy. Checking the ID every time is the real job.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A large Indian bank built an internal policy assistant over its SharePoint documents. In testing a junior employee asked about bonus guidelines and the bot happily quoted from an HR file meant only for senior managers. The retrieval step had indexed every document with no permissions. The fix was permission aware retrieval: each chunk stores who may read it and search filters by the user's groups before anything reaches the model. Masking of account numbers and an audit log were added as well.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson made automations safe with allowlists and approvals. Enterprises need that and more: every request must be tied to a real identity every piece of data must respect existing permissions and every answer must be traceable later. Without these the security team will not let the application go live however good the answers are.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| SSO (single sign on) | Users log in with their company identity such as Microsoft Entra ID or Okta through SAML or OpenID Connect |
| RBAC | Role based access control. Permissions are given to roles such as hr_manager and users get roles |
| Document level permissions | Each document or chunk carries the list of users or groups allowed to read it |
| Permission aware retrieval | Filtering search results by the user's permissions before they reach the model |
| PII | Personally identifiable information such as phone numbers PAN Aadhaar and email addresses |
| Data residency | Keeping data stored and processed in a specific country or region |
| Audit log | A tamper resistant record of who asked what what data was used and what was returned |
| LLM gateway | A central service that all model calls go through for auth quotas logging and routing |

### 3.2 Fundamental principles

The core principle is that the AI never has more access than the user it is acting for. A prompt instruction such as do not reveal salary data is not a control because prompts can be bypassed. Real control happens in code before the model sees anything. The model only receives data this user is already allowed to read. A second principle is that every call is attributable to a person and a team so it can be audited billed and rate limited.

![Simple prototype working for one person one use case with no real constraints compared with an enterprise AI application meeting the security access and scale needs of a whole organization](../images/enterprise-ai-applications/1785916281467-610649897.png)

*This comparison shows exactly what separates a prototype from a genuine enterprise AI application.*

### 3.3 Important components

- Identity: SSO login and a user object with department groups and roles on every request.
- Permission aware data layer: document ACLs copied from the source systems and enforced at query time.
- LLM gateway: one place for provider keys quotas per team model routing retries and logging.
- Data protection: PII masking encryption retention rules and agreements with model providers about data use.
- Guardrails: input and output checks for prompt injection toxic content and leaked secrets.
- Observability and audit: traces cost dashboards quality evaluations and audit logs.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The user signs in through SSO and the app gets their identity and groups.
> - The request goes through the LLM gateway which checks the team's quota.
> - Retrieval searches only documents the user's groups are allowed to read.
> - PII in the retrieved text and the question is masked where the model does not need it.
> - The model answers using only that context.
> - Output checks run and the answer is returned with source links.
> - The request sources used model tokens and cost are written to the audit log.

### 4.2 Internal processing

The hardest part internally is keeping permissions correct. Documents come from SharePoint Google Drive Confluence and databases each with its own permission model. Connectors copy both the content and the permission list into your index. When someone leaves a team or a file is unshared the index must update quickly or the assistant will keep showing that file. Filtering must happen inside the search query rather than after it. Filtering after retrieval returns fewer results and can leak information through counts or summaries.

![Identifying a genuine business need for an AI feature building the feature with proper access control and security testing and rolling out to a real organization-wide user base monitoring and maintaining the feature as a reliable part of the organization](../images/enterprise-ai-applications/1785916283138-674450847.png)

*This flow is exactly the practical process behind turning an AI feature into a genuine enterprise application.*

### 4.3 Data flow

Data flows from source systems through connectors into a vector index with ACL metadata on every chunk. At question time the user's identity flows with the request. The gateway attaches team and cost tags. Retrieval applies an ACL filter. Masked context and the question go to the model provider over an encrypted connection often in an approved region and under a contract that the provider will not train on the data. The answer comes back through output checks to the user. Metadata about the request but often not the full text flows into the audit store.

![Enterprise AI application considerations including security protecting sensitive organizational data access control ensuring only authorized users reach a feature and scale supporting many users reliably at once](../images/enterprise-ai-applications/1785916284986-881499388.png)

*Recognizing these considerations together is exactly what a developer needs to build an AI feature that actually holds up in a large organization.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A common enterprise architecture: a web or chat front end such as Microsoft Teams or Slack sits behind SSO. An API backend calls an LLM gateway. The gateway talks to one or more model providers such as Azure OpenAI Amazon Bedrock or Vertex AI and possibly a self hosted open model for sensitive data. Next to the backend sit a vector database with ACL metadata connectors that sync content and permissions a guardrail service and an observability stack for traces costs and audit logs.

![A large organization needing a reliable secure AI feature feature built with proper security and access control from the start feature tested and rolled out to a real organization-wide user base feature monitored and maintained as a reliable part of the organization](../images/enterprise-ai-applications/1785916286688-197328985.png)

*This end-to-end view is exactly how an enterprise AI application fits into a real large organization's systems.*

### 5.2 Component interaction

- This completes the Building AI Applications with APIs module. The next module covers Frameworks and Tools starting with LangChain.
- Chatbots document Q and A RAG systems agents and automations from this module all need the controls in this lesson before company wide rollout.
- Rate limiting quotas and authentication from the LLM APIs Fundamentals module and caching load balancing and observability from the API Production Concepts module are the building blocks of the gateway.

### 5.3 Scalability considerations

Enterprise scale means thousands of users with very uneven traffic such as everyone asking the HR bot about appraisals in the same week. Provider rate limits are shared across the company so the gateway must divide them fairly with quotas per team and queue or degrade gracefully when limits are hit. Cache answers to common questions route simple requests to smaller models and keep a fallback provider or region for outages.

### 5.4 Where it fits in production

Typical enterprise AI applications are internal knowledge assistants over policies and wikis customer support copilots that draft replies for agents sales assistants over CRM data contract and compliance review tools and coding assistants connected to internal repositories. In each case the AI part is small compared with the integration security and governance work.

---

## 6. Examples

### 6.1 Beginner example

Every request must be tied to a user. This FastAPI endpoint uses a dependency to resolve the caller from a header and rejects unknown callers with 401. In a real system the dependency would validate an SSO token such as a JWT from Entra ID or Okta instead of a fixed key table.

```python
from fastapi import Depends, FastAPI, Header, HTTPException
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

API_KEYS = {"key-asha": {"email": "asha@corp.in", "department": "sales"}}


class Question(BaseModel):
    text: str


def current_user(x_api_key: str = Header(default="")):
    user = API_KEYS.get(x_api_key)
    if user is None:
        raise HTTPException(status_code=401, detail="invalid or missing API key")
    return user


def call_model(prompt):
    return f"(model answer for: {prompt})"


@app.post("/ask")
def ask(question: Question, user: dict = Depends(current_user)):
    answer = call_model(question.text)
    return {"user": user["email"], "answer": answer}


client = TestClient(app)
print(client.post("/ask", json={"text": "Summarise the leave policy"}).status_code)
print(client.post("/ask", json={"text": "Summarise the leave policy"}, headers={"X-API-Key": "key-asha"}).json())
```

Running it prints 401 for the request without a key and then the answer with the user's email for the request with a valid key. Because the user object is available inside the endpoint every later step can apply that user's permissions and quotas.

### 6.2 Intermediate example

Permission aware retrieval with a vector database. Each chunk stores the department that may read it and the query filters on the user's department inside the search. Small hand made embeddings are used so it runs offline. In practice you would use an embedding model.

```python
import chromadb

client = chromadb.EphemeralClient()
docs = client.create_collection(name="company_docs", embedding_function=None)

docs.add(
    ids=["leave", "salary", "pipeline"],
    documents=[
        "Employees get 24 days of paid leave a year.",
        "Band L5 salary range is 28 to 36 lakh per year.",
        "Q3 sales pipeline is 42 crore.",
    ],
    embeddings=[[0.9, 0.1, 0.0], [0.2, 0.9, 0.1], [0.1, 0.2, 0.9]],
    metadatas=[{"department": "all"}, {"department": "hr"}, {"department": "sales"}],
)


def search(query_embedding, user_department):
    result = docs.query(
        query_embeddings=[query_embedding],
        n_results=2,
        where={"department": {"$in": ["all", user_department]}},
    )
    return result["ids"][0]


salary_question = [0.2, 0.8, 0.1]
print("sales user sees:", search(salary_question, "sales"))
print("hr user sees:", search(salary_question, "hr"))
```

Running it prints:

```text
sales user sees: ['leave', 'pipeline']
hr user sees: ['salary', 'leave']
```

Both users asked the same salary question. The sales user never gets the salary chunk because the filter runs inside the search. So the model cannot leak it even if the prompt is attacked.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Microsoft 365 Copilot answers questions over a company's emails chats and files. Microsoft documents that it only uses organisational data the individual user already has at least view permission for using the existing Microsoft 365 permission model. That is permission aware retrieval at very large scale. It also shows why companies clean up overshared files before rolling out such assistants: the AI makes every existing permission mistake easy to find.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete offline sketch of an enterprise request path. It combines document level permissions with department and role checks PII masking a token budget per team and an audit log. The keyword retrieval stands in for a vector search.

```python
import re
from dataclasses import dataclass, field


@dataclass
class User:
    email: str
    department: str
    roles: set


@dataclass
class Doc:
    doc_id: str
    text: str
    allowed_departments: set
    allowed_roles: set = field(default_factory=set)


DOCS = [
    Doc("leave-policy", "Employees get 24 days of paid leave a year.", {"all"}),
    Doc("salary-bands", "Band L5 salary range is 28 to 36 lakh per year.", {"hr"}, {"hr_manager"}),
    Doc("q3-pipeline", "Q3 sales pipeline is 42 crore. Call Ravi at 9876543210.", {"sales"}),
    Doc("vpn-guide", "Install the VPN client before working from home.", {"all"}),
]

TEAM_TOKEN_BUDGET = {"sales": 2000, "hr": 2000, "engineering": 25}
STOP_WORDS = {"what", "is", "the", "how", "many", "do", "i", "a", "of", "on", "my", "to"}
usage = {}
audit_log = []

PII_PATTERNS = [
    (re.compile(r"\b[6-9]\d{9}\b"), "[PHONE]"),
    (re.compile(r"\b[A-Z]{5}\d{4}[A-Z]\b"), "[PAN]"),
]


def can_read(user, doc):
    department_ok = "all" in doc.allowed_departments or user.department in doc.allowed_departments
    role_ok = not doc.allowed_roles or bool(user.roles & doc.allowed_roles)
    return department_ok and role_ok


def mask_pii(text):
    for pattern, label in PII_PATTERNS:
        text = pattern.sub(label, text)
    return text


def retrieve(question, user):
    words = set(question.lower().split()) - STOP_WORDS
    visible = [d for d in DOCS if can_read(user, d)]
    return [d for d in visible if words & set(d.text.lower().replace(".", "").split())]


def ask(user, question):
    tokens = len(question.split()) * 2
    spent = usage.get(user.department, 0)
    if spent + tokens > TEAM_TOKEN_BUDGET.get(user.department, 0):
        audit_log.append((user.email, question, "blocked: budget"))
        return "Your team has used its AI budget for today."
    usage[user.department] = spent + tokens
    docs = retrieve(question, user)
    context = " ".join(mask_pii(d.text) for d in docs)
    audit_log.append((user.email, question, [d.doc_id for d in docs]))
    return context or "I could not find anything you have access to."


if __name__ == "__main__":
    asha = User("asha@corp.in", "sales", {"employee"})
    vikram = User("vikram@corp.in", "hr", {"employee", "hr_manager"})
    dev = User("dev@corp.in", "engineering", {"employee"})

    print("asha  salary:", ask(asha, "what is the L5 salary range"))
    print("vikram salary:", ask(vikram, "what is the L5 salary range"))
    print("asha  pipeline:", ask(asha, "what is the Q3 sales pipeline"))
    print("dev   leave:", ask(dev, "how many days of paid leave"))
    print("dev   vpn:", ask(dev, "how do I install the VPN client on my laptop"))
    print("audit entries:", len(audit_log))
    for entry in audit_log:
        print(" ", entry)
```

Running it prints:

```text
asha  salary: I could not find anything you have access to.
vikram salary: Band L5 salary range is 28 to 36 lakh per year.
asha  pipeline: Q3 sales pipeline is 42 crore. Call Ravi at [PHONE].
dev   leave: Employees get 24 days of paid leave a year.
dev   vpn: Your team has used its AI budget for today.
audit entries: 5
  ('asha@corp.in', 'what is the L5 salary range', [])
  ('vikram@corp.in', 'what is the L5 salary range', ['salary-bands'])
  ('asha@corp.in', 'what is the Q3 sales pipeline', ['q3-pipeline'])
  ('dev@corp.in', 'how many days of paid leave', ['leave-policy'])
  ('dev@corp.in', 'how do I install the VPN client on my laptop', 'blocked: budget')
```

### 7.2 Code explanation

- can_read checks both department and role. The salary document needs the hr department and the hr_manager role. Asha from sales gets nothing even though her question matched it.
- retrieve filters by permission first and searches only the visible documents. The model never sees data the user cannot read.
- mask_pii replaces Indian mobile numbers and PAN numbers before text is sent to the model. Asha's pipeline answer shows [PHONE] instead of the real number.
- TEAM_TOKEN_BUDGET gives each department a daily allowance. Engineering's tiny budget runs out on Dev's second question.
- audit_log records who asked what and which documents were used including blocked requests.

### 7.3 Best coding practices

- Enforce permissions in the backend and inside the retrieval query never only in the prompt or the UI.
- Pass a user object through every layer so logs quotas and permissions all use the same identity.
- Keep provider API keys only in the gateway never in front end code or individual services.
- Mask or drop PII the model does not need before sending it to an external provider.
- Store the sources used for each answer so users and auditors can verify it.
- Write tests that try to read other teams' data and run them in CI.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Authlib or the Microsoft Authentication Library (MSAL) for OIDC and Entra ID sign in.
- Microsoft Presidio for detecting and masking PII in text.
- LiteLLM as an open source gateway with keys budgets and logging per team across many providers.
- OpenTelemetry plus LLM tracing tools such as Langfuse for traces and cost tracking.

### 8.2 Frameworks

Managed platforms such as Azure OpenAI and Azure AI Foundry Amazon Bedrock and Google Vertex AI give enterprise features out of the box. These include private networking regional deployment IAM based access and contracts that cover data use. Agent and RAG frameworks such as LangChain LangGraph and LlamaIndex covered in the next module sit on top of these platforms.

### 8.3 Tools

Vector databases with metadata filtering such as pgvector Pinecone Weaviate Qdrant and Elasticsearch hold permission aware indexes. Load testing tools such as Locust and k6 check behaviour under appraisal week traffic. Red team tools and prompt injection test suites check guardrails before launch.

### 8.4 When to use each

Use a managed cloud platform when the company already runs on that cloud and needs regional and network controls quickly. Use an open source gateway like LiteLLM when you call several providers and need budgets per team. Use a self hosted open model for data that policy says must never leave your network. Use document level ACL filtering for any shared knowledge base even a small one.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Employees and customers get AI help on real company data without breaking existing access rules.
- Central gateways quotas and logs make cost and usage visible per team.
- Audit trails and source links make answers verifiable for compliance.
- Shared infrastructure lets new AI use cases launch faster once the platform exists.

### 9.2 Drawbacks

- Identity permissions and connectors take far more effort than the AI part.
- Permission sync across many source systems is hard to get fully right and lag can cause leaks.
- Security legal and procurement reviews can take months.
- Strict controls such as masking and regional hosting can reduce answer quality or limit model choice.

### 9.3 Trade-offs

The main trade off is speed against control. A team can ship a demo in a week with a provider key and a folder of files but it will not pass a security review. A full platform with SSO ACLs a gateway and audits takes months but every later use case reuses it. Many companies start with one narrow low risk use case on a strong foundation rather than many quick pilots.

### 9.4 Common mistakes

- Indexing all documents into one vector store with no ACL metadata.
- Relying on a system prompt to keep confidential data private.
- Sharing one provider API key across all teams so nobody can tell who spent what.
- Logging full prompts that contain PII into a general log system everyone can read.
- Ignoring the provider's data retention and training terms.
- Rolling out to everyone at once instead of a pilot group first.

---

## 10. Best Practices

### 10.1 Industry standards

Common industry practice is to follow security frameworks such as the OWASP Top 10 for LLM Applications and the NIST AI Risk Management Framework and to keep ISO 27001 or SOC 2 controls in place. In India the Digital Personal Data Protection Act 2023 sets rules for processing personal data. Sector regulators such as RBI add their own expectations for banks.

### 10.2 Optimization techniques

Roll out in stages: a pilot group then one department then the company. Use the gateway to route each request to the cheapest model that meets quality cache frequent answers and summarise long histories. Precompute permission groups so ACL filters stay fast.

### 10.3 Performance recommendations

Set service level objectives for latency and availability and measure them per team. Run an evaluation set of real questions with known answers after every prompt model or index change. Also run a permission test set where users must not see certain documents. Treat any leak in that set as a release blocker.

---

## 11. Real Company Usage

### 11.1 Microsoft 365 Copilot

Microsoft 365 Copilot works over a company's Microsoft 365 data and documents that it only surfaces content the user already has permission to access. Microsoft also offers Azure OpenAI for companies building their own applications with enterprise network and data controls.

### 11.2 Google Vertex AI and Gemini for Workspace

Google offers Gemini models through Vertex AI with IAM access control regional deployment options and enterprise data governance. Gemini is also available inside Google Workspace with admin controls.

### 11.3 Salesforce Einstein Trust Layer

Salesforce describes an Einstein Trust Layer that sits between its CRM and the LLMs it uses. It provides data masking zero data retention agreements with model providers toxicity checks and an audit trail.

### 11.4 Notion AI

Notion AI can answer questions across a workspace and only uses pages the asking user is able to access.

### 11.5 Slack AI

Slack AI summarises channels and answers questions in Slack. Slack states that it only uses data the user can already see in Slack.

### 11.6 Glean

Glean is an enterprise search and assistant product that connects to many workplace apps and enforces each source system's permissions when it returns results.

### 11.7 Production architecture

A typical production architecture: SSO in front an API backend with a user object on every call an LLM gateway with quotas and routing permission aware retrieval synced from source systems PII masking and guardrails approved model providers in the right region and full tracing cost and audit logs.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a permission aware company handbook assistant for three departments: sales HR and engineering. Some documents are for everyone and some are restricted to one department or one role.

### 12.2 Step-by-step implementation

1. Create about ten documents with department and role ACLs and load them into Chroma with metadata.
2. Add a FastAPI endpoint that resolves the user from a header and passes their department and roles to retrieval.
3. Filter inside the vector query by department and check roles before building the prompt.
4. Mask phone numbers and PAN numbers in the context and log each request with sources used.
5. Write tests where each user tries to read another department's restricted document and assert that it never appears.

### 12.3 Production-ready approach

A production ready version replaces the header with SSO tokens and syncs documents and permissions from the real source systems. It sends model calls through a gateway with team budgets and runs evaluation and permission tests in CI. It launches to a pilot group with dashboards for quality cost and access.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The classic bug is a permission leak: a document indexed without ACLs a permission change that never synced or a filter applied after retrieval instead of inside it. Other common bugs are PII appearing in logs one team exhausting a shared rate limit for everyone and cached answers being shown to users who should not see them. Cache keys must include the user's permission scope.

### 13.2 Debugging techniques

For a reported leak take the request ID from the audit log list the chunks that were retrieved and compare each chunk's ACL with the user's groups at that time. Then check when the source permission last changed and when the index last synced. For quality problems replay the request with the same model prompt version and retrieved context.

### 13.3 Monitoring

Monitor latency errors and cost per team quota usage the share of answers with sources user feedback and guardrail hits. Watch permission sync lag and connector failures closely because a stale index is a security problem not only a freshness problem.

### 13.4 Logging

Log the user ID team request ID model prompt version retrieved document IDs token counts cost and guardrail results. Keep full prompt and answer text only where policy allows in a restricted store with a defined retention period.

### 13.5 Security

Follow least privilege everywhere. Each service and connector should get only the access it needs. Protect against prompt injection inside retrieved documents mask PII and encrypt data in transit and at rest. Sign agreements with model providers on data use and retention. Have the security team review the system against the OWASP Top 10 for LLM Applications before launch.

### 13.6 Cost optimization

Give each team a budget through the gateway and show them their spending. Route routine requests to smaller models cache frequent answers and trim context. Review the largest consumers every month. Right size self hosted model servers based on real traffic instead of peak guesses.

---

## 14. Summary

### 14.1 Key takeaways

- An enterprise AI application adds identity permissions data protection cost control and auditability around the model.
- The AI must never have more access than the user it acts for. Enforce this in code and in the retrieval query.
- An LLM gateway centralises keys quotas routing and logging.
- PII masking provider data agreements and regional hosting address privacy and compliance.

### 14.2 Important points to remember

- Prompts are not access control.
- Every request carries a user identity from SSO.
- Test for permission leaks as seriously as for wrong answers.
- This completes the Building AI Applications with APIs module. The next module covers Frameworks and Tools starting with LangChain.

### 14.3 Quick revision

An enterprise AI application turns a working prototype into something a company can trust. It needs SSO identity permission aware retrieval PII masking an LLM gateway with quotas and full audit logs. This completes the Building AI Applications with APIs module. The next module covers Frameworks and Tools starting with LangChain.

