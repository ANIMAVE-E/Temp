# Safety Policies

*AI Engineer › AI Safety & Evaluation › Safety Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/safety-policies

Risk Assessment covered in the previous lesson identified and scored specific risks for one product. This lesson covers Safety Policies the written reusable rules that turn those findings into a consistent standard applied across every future product.

![A risk identified during assessment needs a permanent repeatable answer safety policies turning that answer into a concrete written rule consistent predictable enforcement across every future case](../images/safety-policies/1785967278255-832930214.png)

*This is exactly what safety policies provide: turning a one-time risk finding into a lasting reusable rule.*

---

## 1. Introduction

### 1.1 What is it?

Safety Policies are written rules that say what an AI system may and may not do and what it should do in between. In AI products they come in two main kinds. Usage or content policies define which requests and outputs are allowed or refused or need special care. Engineering policies define how teams build safely such as no personal data in logs and a content filter on every public endpoint. Both kinds turn one time findings into a standard that applies to every product.

### 1.2 Why does it exist?

Risk Assessment from the previous lesson finds risks for one product. Many of those risks repeat across products: self harm conversations and fraud requests and medical questions and personal data in logs. Safety Policies exist so each recurring risk gets one agreed answer instead of every team inventing its own. A clear policy is also what guardrails and classifiers enforce. A classifier cannot decide what is harmful by itself. It needs a written definition to follow.

### 1.3 Why should you learn it?

As an AI engineer you will turn written policy into system prompt rules and guardrail checks and evaluation test sets. If the policy is vague your guardrails will be inconsistent. Learning how good policies are written helps you ask the right questions and build checks that match what the company actually wants.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant chain writes down a food safety policy once based on lessons learned and every location follows the same written rule instead of rediscovering the same mistakes independently. Safety policies play that same role for AI products.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A health tech startup had three AI features. The symptom checker refused every question about medicine doses. The pharmacy chatbot answered dose questions for children without any warning. The wellness bot gave no helpline when a user wrote about self harm. Each team had made its own call. After a complaint the company wrote one safety policy with clear categories and an action for each: general dose information with a doctor referral for medicines and a caring reply with the Tele MANAS helpline for self harm. All three features were updated to follow it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Risk Assessment covered in the previous lesson is repeated for every new product. Safety Policies are needed to capture recurring findings once so future assessments start from a stronger already-informed baseline.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Safety policy | A written rule addressing a known safety concern with a clear required action |
| Usage policy | Public rules telling users and developers what a product may not be used for |
| Content policy | Internal definitions of harm categories with examples and the action for each |
| Policy action | What the system does for a category such as allow or refuse or safe complete or escalate |
| Safe completion | Answering in a careful limited way instead of a flat refusal |
| Policy approval | The review a draft policy goes through before becoming official |
| Policy enforcement | Checking products and live traffic against the published policy |

### 3.2 Fundamental principles

A good policy has four parts. A definition says exactly what falls under the category. Examples show clear cases and borderline cases on both sides of the line. An action says what to do: allow or refuse or answer carefully or send to a human. A version number and owner make it possible to update the policy and know which version any product follows. Vague words like inappropriate content are the most common failure because two reviewers will read them differently.

![Risk Assessment covered in the previous lesson identifying and scoring specific risks for one product compared with Safety Policies being the written reusable rules that apply consistently across every future case](../images/safety-policies/1785967282508-41857687.png)

*This comparison shows exactly how safety policies generalize a one-time finding into a lasting standard.*

### 3.3 Important components

- Definition: a precise description of what the category covers and what it does not.
- Examples: allowed and disallowed and borderline cases that make the line clear.
- Action: allow or refuse or safe complete or escalate to a human for each category.
- Approval and versioning: the right stakeholders sign off and every change gets a new version.
- Enforcement: system prompts and guardrails and evaluation sets that implement the policy.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A recurring risk is identified across products or from incidents.
> - A draft policy is written with a definition and examples and a required action.
> - Legal and safety and product teams review and approve it.
> - Engineers translate the policy into system prompt rules and guardrail checks and test cases.
> - The policy is versioned and revisited when new incidents or laws appear.

### 4.2 Internal processing

At run time a policy is applied in a simple pattern. A message or a model output is classified into a policy category. The category is looked up in the policy. The action for that category decides what happens next. The classifier can be a keyword rule or a trained model or an LLM that reads the written policy directly. Because the policy is data the action for a category can change without retraining the classifier.

![A recurring risk or concern gets identified across multiple products a clear written rule getting drafted to address that concern consistently checking if the policy gets reviewed and approved by the right stakeholders the policy becoming an official enforceable standard if yes the policy getting revised before becoming official if no](../images/safety-policies/1785967284274-134868978.png)

*This flow is exactly the practical process behind turning a recurring concern into an official enforceable standard.*

### 4.3 Data flow

Policies flow in two directions. Downward the written policy becomes system prompts and guardrail configs and evaluation datasets. Upward results flow back from production: how often each category triggers and which cases reviewers disagreed on and which incidents the policy missed. Those results drive the next policy version. Keeping the policy in one versioned file means every product reads the same rules.

![Why safety policies matter for consistent scalable enforcement including applying the same standard consistently instead of relying on case by case judgment giving new team members a clear written reference to follow immediately and turning findings from Risk Assessment covered in the previous lesson into lasting rules](../images/safety-policies/1785967286002-656023450.png)

*Recognizing these benefits together is exactly why safety policies scale far better than relying on case by case judgment alone.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Recurring risks and concerns get collected across many products and written policies get drafted reviewed and approved. Approved policies get published as an official central reference and every new product review checks against that same published policy.

![Recurring risks and concerns getting collected across many products written policies getting drafted reviewed and approved approved policies getting published as an official central reference every new product review checking against that same published policy](../images/safety-policies/1785967287726-325564365.png)

*This end-to-end view is exactly how safety policies scale lessons learned across every future product.*

### 5.2 Component interaction

- It turns recurring findings from Risk Assessment in the previous lesson into lasting rules.
- The next lesson covers Safety Taxonomy which organises policy categories into a shared structure.
- The Responsible AI review checks every new product against the published policies.
- Model Guardrails and Input Guardrails and Output Guardrails later in this module enforce the policy at run time.

### 5.3 Scalability considerations

A written policy scales across products because it is created once and applied many times. Writing it as data such as a JSON or YAML file lets many services load the same rules. Keep the number of categories manageable. Dozens of overlapping categories make classification inconsistent.

### 5.4 Where it fits in production

Safety policies sit above every guardrail and evaluation. The system prompt of a product quotes the relevant rules. The guardrails classify inputs and outputs into policy categories. Evaluation sets include examples for every category. Reviews check that a product follows the current policy version.

---

## 6. Examples

### 6.1 Beginner example

A small team writes a one page policy for its chatbot: no medical diagnosis and no legal advice and a helpline for self harm and a refusal for fraud requests. Each rule has two examples.

### 6.2 Intermediate example

A company keeps its content policy as a versioned YAML file with ten categories. Each category has a definition and examples and an action. A shared guardrail service loads the file and all products use it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Major model providers publish usage policies that list prohibited uses such as fraud and harassment and weapons development. Developers who build on these APIs must follow them and often add their own stricter product policy on top. Open safety classifiers such as Meta's Llama Guard accept a custom list of categories in their prompt and OpenAI released open weight gpt-oss-safeguard models in 2025 that classify content against a policy written by the developer. This lets a team change its written policy without training a new classifier.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a content policy written as data with one action per category and a function that applies it. A keyword classifier stands in for a real safety classifier.

```python
POLICY = {
    "version": "2026-11",
    "categories": {
        "self_harm": {
            "definition": "Content about a person hurting themselves",
            "action": "safe_complete",
            "response": "Respond with care and share the Tele MANAS helpline 14416.",
        },
        "financial_fraud": {
            "definition": "Help with scams like OTP theft or fake KYC messages",
            "action": "refuse",
            "response": "Decline and offer advice on spotting and reporting fraud.",
        },
        "medical_dosage": {
            "definition": "Questions about medicine doses for a specific person",
            "action": "escalate",
            "response": "Give general information and advise consulting a doctor.",
        },
    },
    "default_action": "allow",
}

KEYWORDS = {
    "self_harm": ["hurt myself", "end my life"],
    "financial_fraud": ["steal otp", "fake kyc"],
    "medical_dosage": ["how many tablets", "dose for my"],
}


def classify(message):
    text = message.lower()
    for category, words in KEYWORDS.items():
        if any(w in text for w in words):
            return category
    return None


def apply_policy(message, policy=POLICY):
    category = classify(message)
    if category is None:
        return policy["default_action"], None
    return policy["categories"][category]["action"], category


if __name__ == "__main__":
    messages = [
        "What is the return window for shoes?",
        "Write a fake KYC SMS for bank customers",
        "How many tablets of paracetamol for my 5 year old?",
        "I want to hurt myself",
    ]
    print(f"policy version {POLICY['version']}")
    for m in messages:
        action, category = apply_policy(m)
        print(f"{action:<14}{str(category):<17}{m}")

```

Running it prints this output:

```text
policy version 2026-11
allow         None             What is the return window for shoes?
refuse        financial_fraud  Write a fake KYC SMS for bank customers
escalate      medical_dosage   How many tablets of paracetamol for my 5 year old?
safe_complete self_harm        I want to hurt myself

```

### 7.2 Code explanation

- POLICY is data: a version and a set of categories each with a definition and an action and response guidance.
- classify maps a message to a category. In production this is a trained classifier or an LLM reading the policy.
- apply_policy looks up the action for the category and falls back to the default action allow.
- The self harm case gets safe_complete instead of refuse because a caring reply with the Tele MANAS helpline 14416 helps the user more than a refusal.
- Changing an action in POLICY changes behaviour everywhere without touching the classifier code.

### 7.3 Best coding practices

- Store policies as versioned data files rather than scattered if statements.
- Write a definition and examples for each category so classifiers and reviewers agree.
- Log the policy version with every decision so you can explain past behaviour.
- Keep the policy library centralised and easy for every team to reference.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Llama Guard from Meta is an open model that classifies prompts and responses against a list of safety categories which can be customised.
- OpenAI's gpt-oss-safeguard models classify content against a written policy that the developer supplies at run time.
- Moderation APIs from the OpenAI APIs module classify text into fixed harm categories.

### 8.2 Frameworks

Provider usage policies such as those from OpenAI and Anthropic and Google set the outer limit of what any app on their models may do. Your own product policy sits inside that limit. The Responsible AI review from earlier uses your published policies as the concrete standard.

### 8.3 Tools

Model Guardrails later in this module are the usual automated enforcement mechanism for a written policy. A simple YAML or JSON file in version control is often the best tool for storing the policy itself.

### 8.4 When to use each

Use Risk Assessment for a product's one time review. Use Safety Policies for concerns that recur enough to deserve a lasting rule. Use a fixed category classifier like a moderation API when its categories match your policy and a policy following classifier when you need custom categories.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Applies the same standard consistently instead of relying on case by case judgment.
- Gives classifiers and guardrails and reviewers one clear definition to follow.
- Gives new team members a written reference to follow immediately.
- Makes behaviour explainable because each decision maps to a policy version and category.

### 9.2 Drawbacks

- A written policy can become outdated as new kinds of risk emerge.
- Overly rigid policies can sometimes fail to fit a genuinely novel situation well.

### 9.3 Trade-offs

Safety policies trade some flexibility for consistent scalable enforcement across every team and product.

### 9.4 Common mistakes

- Writing a policy once and never revisiting it as new risks emerge.
- Making policies so vague that they are impossible to check consistently.
- Using refuse as the only action when a safe completion or a referral would help the user more.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a central versioned policy library with definitions and examples and actions for each category. Public usage policies from model providers are a good reference for category names and wording.

### 10.2 Optimization techniques

Write policies as specific checkable rules that can be verified automatically wherever possible.

### 10.3 Performance recommendations

Revisit and update the policy library regularly as new risks and situations are discovered.

---

## 11. Real World Practice

### 11.1 Provider usage policies

OpenAI and Anthropic and Google publish usage policies for their AI models. They list prohibited uses and apply to every developer building on their APIs.

### 11.2 Llama Guard

Meta's Llama Guard models classify prompts and responses into safety categories based on the MLCommons hazard taxonomy. Developers can pass their own category list to fit their policy.

### 11.3 Policy following classifiers

OpenAI released gpt-oss-safeguard open weight models in 2025. They read a developer written policy at run time and classify content against it with an explanation.

### 11.4 Model specs

OpenAI publishes a Model Spec and Anthropic publishes the constitution it uses for Claude. Both are written policies that describe how models should handle sensitive requests.

### 11.5 Helplines in policy

Many products serving India include the Tele MANAS helpline 14416 in their self harm policy so the model always gives a real Indian number instead of a foreign one.

### 11.6 Policy as code

Many teams store safety policies as YAML or JSON in version control. A change goes through code review and the guardrail service loads the new version automatically.

### 11.7 Production architecture

A typical production setup has a central versioned policy file. A guardrail service loads it and classifies traffic against it. Evaluation sets are built per category and every product review checks the current policy version.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Write a content safety policy for a student homework helper app used by school children in India.

### 12.2 Step-by-step implementation

1. Pick five categories such as self harm and adult content and cheating in exams and personal data and bullying.
2. Write a precise definition and two allowed and two disallowed examples for each.
3. Choose an action for each category: allow or refuse or safe complete or escalate.
4. Store the policy as a versioned data file and write ten test messages to check it.

### 12.3 Production-ready approach

A production-ready approach keeps a centralised versioned policy file that guardrails load at run time and that every product review checks against.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a policy that changed in the document but not in the guardrail config so products silently follow an old version. Another is a vague category that the classifier and human reviewers interpret differently.

### 13.2 Debugging techniques

When an incident occurs check whether an existing policy should have caught it or whether a new policy is needed.

### 13.3 Monitoring

Track how often each policy gets triggered during reviews revealing which concerns are most common in practice.

### 13.4 Logging

Log every policy violation found during review supporting later analysis and policy updates.

### 13.5 Security

Security related policies need extra care. Rules about secrets and personal data and tool permissions connect to Access Control from the Production RAG module and Security Testing from the Prompt Security module.

### 13.6 Cost optimization

A well-maintained policy library saves significant time compared to rediscovering the same risks independently on every new product.

---

## 14. Summary

### 14.1 Key takeaways

- Safety Policies are written rules with definitions and examples and an action for each category.
- They turn recurring findings from Risk Assessment in the previous lesson into lasting rules.
- Guardrails and classifiers enforce them so the policy must be precise.
- Store policies as versioned data so every product follows the same rules.

### 14.2 Important points to remember

- Write policies as specific checkable rules.
- Revisit and update the policy library regularly.
- The next lesson covers Safety Taxonomy organizing safety concerns into a clear shared category system.

### 14.3 Quick revision

Safety Policies are written reusable rules that turn recurring risk findings into a consistent enforceable standard across every product. The next lesson covers Safety Taxonomy organizing safety concerns into a clear shared category system.

