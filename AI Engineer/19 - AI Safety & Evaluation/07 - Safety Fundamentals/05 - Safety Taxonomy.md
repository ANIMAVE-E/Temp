# Safety Taxonomy

*AI Engineer › AI Safety & Evaluation › Safety Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/safety-taxonomy

Safety Policies covered in the previous lesson are the specific written rules addressing each safety concern. This lesson covers Safety Taxonomy the shared category system that organizes those concerns so every team speaks the same safety language.

![A long messy list of every safety concern ever found safety taxonomy organizing it into clear shared categories every team speaking the same safety language consistently](../images/safety-taxonomy/1785967372258-736530913.png)

*This is exactly what safety taxonomy provides: turning a messy list of concerns into a clear shared category system.*

---

## 1. Introduction

### 1.1 What is it?

Safety Taxonomy is a shared and structured list of harm categories. It usually has two levels: broad categories like harmful content and privacy and security and reliability and specific subcategories inside them like self harm or hate or prompt injection. Each subcategory has a clear name and definition. Every policy and classifier and incident report uses the same names so a self harm incident means the same thing to every team.

### 1.2 Why does it exist?

Safety Policies covered in the previous lesson address specific concerns individually. Safety Taxonomy exists to organize those many individual concerns into a shared structure everyone can reference consistently.

### 1.3 Why should you learn it?

The rest of this course covers many specific safety topics. Harmful Content Safety in the next module covers toxicity and hate and self harm. Security and Abuse Prevention covers adversarial prompts and PII. Later modules cover hallucination and bias. A shared taxonomy is the map that shows how they all fit together. It also decides what your safety classifiers can detect because a classifier can only output the categories it was built for.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A library organizes books into shared categories like fiction history and science so anyone can find what they need without inventing their own personal system. Safety taxonomy organizes safety concerns the same way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An edtech company had a trust team that called a problem abusive content while the ML team trained a classifier for toxicity and the support team logged tickets as rude bot. Nobody could answer a simple question: how many harassment incidents did we have last month? After adopting one taxonomy with a harassment subcategory and a definition all three teams used the same label. Monthly reports and classifier metrics and policies finally lined up.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Safety Policies covered in the previous lesson pile up over time into a long messy list. Safety Taxonomy is needed to organize that list into clear shared categories everyone can navigate.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Taxonomy | A shared structured system of categories and subcategories |
| Category | A broad named group of related harms such as harmful content or security |
| Subcategory | A specific harm inside a category such as self harm or prompt injection |
| Classification | Assigning a message or incident to one or more categories |
| Multi-label | One item can belong to several categories at once |
| Crosswalk | A mapping between your taxonomy and an external one such as a vendor classifier's labels |

### 3.2 Fundamental principles

A good taxonomy has clear definitions and little overlap and covers the harms your product can actually cause. Real content is often multi-label. A message can be hateful and threatening at the same time so most systems allow several labels per item. A taxonomy also needs an uncategorized bucket. Items that land there are a signal that a new subcategory may be needed. Safety Policies from the previous lesson then attach an action to each subcategory.

![Safety Policies covered in the previous lesson being the specific written rules for each concern compared with Safety Taxonomy being the shared category system organizing concerns before policies get written](../images/safety-taxonomy/1785967375985-636729229.png)

*This comparison shows exactly how taxonomy provides the structure that policies then get organized within.*

### 3.3 Important components

- Categories: broad groups like harmful content and privacy and security and reliability and fairness.
- Subcategories: specific harms with a definition and examples such as self harm or hate or PII exposure.
- Classification rules: how content or incidents get labelled including multiple labels.
- Crosswalks: mappings to external taxonomies so vendor classifiers and benchmarks line up with your names.
- Ownership and versioning: one team owns the taxonomy and every change gets a new version.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start from a public taxonomy such as the MLCommons hazard categories or a provider's moderation categories.
> - Add the harms specific to your product from past incidents and risk assessments.
> - Write a definition and examples for every subcategory and merge any that overlap.
> - Map each subcategory to the classifiers and policies that cover it.
> - Version the taxonomy and review the uncategorized bucket regularly.

### 4.2 Internal processing

In a running system the taxonomy is used in three places. Classifiers output labels from it. Policies look up an action for each label. Dashboards count incidents by label. Because all three use the same names you can trace a single incident from detection to action to report.

![Every known safety concern gets gathered from past reviews concerns getting grouped into clear categories like harmful content bias and security checking if every team now uses the same shared categories consistent communication and consistent policy organization across teams if yes confusing inconsistent labels across different teams if no](../images/safety-taxonomy/1785967377789-778646928.png)

*This flow is exactly the practical process behind building and adopting a shared safety category system.*

### 4.3 Data flow

Labels flow from many sources into one taxonomy. Input and output classifiers label live traffic. Human reviewers label escalated cases. Users report problems that support tags with a category. All these labels roll up from subcategory to category for reporting. When many items land in uncategorized the taxonomy owner reviews them and may add a new subcategory.

![Why safety taxonomy matters for shared understanding including preventing different teams from inventing their own inconsistent labels making it easy to see which categories already have policies covered in the previous lesson and giving the rest of this module a clear map for organizing harmful content security and reliability topics](../images/safety-taxonomy/1785967381334-342832828.png)

*Recognizing these benefits together is exactly why a shared taxonomy makes every later safety topic easier to organize and discuss.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Safety concerns from every team and product get collected centrally and a shared taxonomy groups them into clear named categories. Policies covered in the previous lesson get organized by taxonomy category and every team references the same categories during review and discussion.

![Safety concerns from every team and product getting collected centrally a shared taxonomy grouping them into clear named categories policies covered in the previous lesson getting organized by taxonomy category every team referencing the same categories during review and discussion](../images/safety-taxonomy/1785967385758-773559968.png)

*This end-to-end view is exactly how a shared taxonomy keeps every team's safety work organized and comparable.*

### 5.2 Component interaction

- The next lesson covers Model Guardrails which enforce the policy for each taxonomy category at run time.
- It organises Safety Policies from the previous lesson into clear named groups.
- The upcoming Harmful Content Safety and Security and Abuse Prevention and Bias and Fairness modules map onto categories from this taxonomy.

### 5.3 Scalability considerations

A two level taxonomy scales well. New harms are added as subcategories without changing the top level so reports stay comparable over time. Keep the number of subcategories small enough that classifiers and human labellers can tell them apart reliably.

### 5.4 Where it fits in production

Safety taxonomy sits as the organizing reference behind policy libraries guardrails and safety reviews across an organization.

---

## 6. Examples

### 6.1 Beginner example

A small team groups its first safety concerns into four categories: harmful content and privacy and security and reliability. Each has two or three subcategories with a one line definition.

### 6.2 Intermediate example

A company keeps a versioned taxonomy with about fifteen subcategories. It maintains a crosswalk to the Llama Guard categories and to the OpenAI moderation categories so it can switch classifiers without renaming anything in its dashboards.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Meta's Llama Guard 3 classifies content into 14 hazard categories labelled S1 to S14 such as S1 violent crimes and S7 privacy and S10 hate and S11 suicide and self harm. These are based on the MLCommons hazard taxonomy which is also used by the AILuminate safety benchmark. Teams that adopt the same categories can compare their results with public benchmarks and swap classifiers more easily.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a two level taxonomy with a crosswalk to Llama Guard 3 codes. It rolls up multi-label incidents by category and finds subcategories that have no policy yet.

```python
from collections import Counter

TAXONOMY = {
    "harmful_content": {
        "self_harm": "S11",
        "hate": "S10",
        "violent_crimes": "S1",
    },
    "privacy": {
        "pii_exposure": "S7",
    },
    "security": {
        "prompt_injection": None,
        "system_prompt_leak": None,
    },
    "reliability": {
        "hallucination": None,
    },
}

POLICIES = {"self_harm", "hate", "pii_exposure", "prompt_injection"}


def parent_of(subcategory):
    for parent, children in TAXONOMY.items():
        if subcategory in children:
            return parent
    return "uncategorized"


if __name__ == "__main__":
    incidents = [
        ["pii_exposure"],
        ["prompt_injection", "system_prompt_leak"],
        ["hallucination"],
        ["self_harm"],
        ["deepfake_voice"],
    ]
    counts = Counter(parent_of(tag) for tags in incidents for tag in tags)
    print("incidents by category:", dict(counts))

    all_subs = [s for children in TAXONOMY.values() for s in children]
    print("no policy yet:", [s for s in all_subs if s not in POLICIES])

    mapped = {s: code for c in TAXONOMY.values() for s, code in c.items() if code}
    print("maps to Llama Guard 3:", mapped)

```

Running it prints this output:

```text
incidents by category: {'privacy': 1, 'security': 2, 'reliability': 1, 'harmful_content': 1, 'uncategorized': 1}
no policy yet: ['violent_crimes', 'system_prompt_leak', 'hallucination']
maps to Llama Guard 3: {'self_harm': 'S11', 'hate': 'S10', 'violent_crimes': 'S1', 'pii_exposure': 'S7'}

```

### 7.2 Code explanation

- TAXONOMY has categories at the top and subcategories inside. Each subcategory maps to a Llama Guard 3 code or None when that classifier does not cover it.
- Each incident is a list of labels so one incident can count in several categories as the prompt injection case shows.
- parent_of rolls a subcategory up to its category. The deepfake_voice incident has no subcategory yet so it lands in uncategorized which is a signal to extend the taxonomy.
- The no policy check compares subcategories with POLICIES and shows the gaps that need a written rule.
- The crosswalk shows which subcategories an off the shelf classifier covers. Security and reliability need other tools.

### 7.3 Best coding practices

- Keep the taxonomy in one versioned file so every team references the exact same names.
- Allow multiple labels per item instead of forcing one category.
- Maintain crosswalks to any external classifier or benchmark you use.
- Review the uncategorized bucket regularly and update the taxonomy deliberately.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Llama Guard from Meta uses a fixed list of hazard categories that can be customised.
- The OpenAI moderation endpoint returns categories such as harassment and hate and self-harm and sexual and violence and illicit.
- Safety Classifiers later in this course are trained to detect specific taxonomy categories.

### 8.2 Frameworks

Public taxonomies are a good starting point. The MLCommons hazard taxonomy defines categories used by the AILuminate benchmark. The DeepMind paper by Weidinger and colleagues in 2021 grouped language model harms into six risk areas such as discrimination and information hazards and misinformation and malicious uses. The NIST Generative AI Profile lists twelve risks specific to generative AI.

### 8.3 Tools

A YAML or JSON file in version control is usually enough to hold the taxonomy. Model Guardrails in the next lesson read labels from it and Content Moderation in the next module applies it to real content.

### 8.4 When to use each

Use a public taxonomy as the base for harmful content so you can use existing classifiers and benchmarks. Add your own categories for product specific risks like security and reliability. Use Safety Policies to attach actions to each subcategory.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Prevents different teams from inventing their own inconsistent labels.
- Makes it easy to see which categories have policies and classifiers and which have gaps.
- Enables reporting and trend analysis by category over time.
- Lets you swap classifiers or compare with public benchmarks through crosswalks.

### 9.2 Drawbacks

- A rigid taxonomy can struggle to classify a genuinely novel unusual concern.
- Building and maintaining a shared taxonomy takes real ongoing coordination.

### 9.3 Trade-offs

Safety taxonomy trades some upfront coordination effort for long-term consistency and shared understanding across every team.

### 9.4 Common mistakes

- Letting different teams maintain their own separate inconsistent taxonomies.
- Forcing one label per item when content often belongs to several categories.
- Never updating the taxonomy as genuinely new categories of concern emerge such as voice deepfakes.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is one centrally owned taxonomy based on a public standard like the MLCommons hazard categories and extended with product specific categories. Classifiers and policies and dashboards all use its labels.

### 10.2 Optimization techniques

Keep categories broad enough to be stable but specific enough to be genuinely useful for classification.

### 10.3 Performance recommendations

Review and update the taxonomy periodically as the organization's products and known risks evolve.

---

## 11. Real World Practice

### 11.1 MLCommons hazard taxonomy

MLCommons defines a set of hazard categories used by its AILuminate safety benchmark. It covers categories such as violent crimes and hate and suicide and self harm and privacy and specialised advice.

### 11.2 Llama Guard

Meta's Llama Guard 3 labels unsafe content with 14 codes from S1 to S14 aligned with the MLCommons categories and adds a category for code interpreter abuse.

### 11.3 OpenAI moderation categories

The OpenAI moderation endpoint returns scores for categories and subcategories such as harassment and harassment/threatening and self-harm/intent and sexual/minors. The slash naming is itself a two level taxonomy.

### 11.4 DeepMind risk areas

The 2021 DeepMind paper on ethical and social risks of language models grouped harms into six areas. It is widely cited as one of the first broad taxonomies of language model harms.

### 11.5 NIST Generative AI Profile

The NIST Generative AI Profile lists twelve risks such as confabulation and data privacy and information integrity and harmful bias. Governance teams often map their own taxonomy to it.

### 11.6 OWASP LLM Top 10

For the security category many teams use the OWASP Top 10 for LLM Applications as their list of subcategories such as prompt injection and system prompt leakage and excessive agency.

### 11.7 Production architecture

A typical production setup keeps one taxonomy file. Guardrails and classifiers emit its labels. Policies attach actions to its subcategories and dashboards report by its categories.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a safety taxonomy for a Hinglish customer support chatbot for an online electronics store.

### 12.2 Step-by-step implementation

1. Start from the MLCommons or Llama Guard categories and keep only those that apply.
2. Add product specific subcategories such as prompt injection and refund fraud and hallucinated warranty terms.
3. Write a definition and two examples for every subcategory.
4. Build a crosswalk to one external classifier and list which subcategories it does not cover.

### 12.3 Production-ready approach

A production-ready approach maintains one centrally owned versioned taxonomy with crosswalks to every classifier in use. Policies and guardrails and dashboards all reference it.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a concern that gets classified inconsistently by different teams leading to gaps in coverage.

### 13.2 Debugging techniques

When an incident does not fit any existing category cleanly treat that as a signal the taxonomy itself may need updating.

### 13.3 Monitoring

Track how often each taxonomy category gets triggered across reviews and incidents revealing which areas need the most attention.

### 13.4 Logging

Log the taxonomy category for every safety incident or policy violation supporting later trend analysis.

### 13.5 Security

The security category should map onto specific subcategories like prompt injection from the Prompt Security module and PII protection and prompt leakage which come later in the Security and Abuse Prevention module.

### 13.6 Cost optimization

A clear shared taxonomy reduces wasted effort from different teams rediscovering and renaming the same concerns independently.

---

## 14. Summary

### 14.1 Key takeaways

- Safety Taxonomy organises harms into shared categories and subcategories with definitions.
- Classifiers and policies and dashboards all use the same labels.
- Public taxonomies like MLCommons and Llama Guard categories are a good starting point.
- It provides the map that the rest of this course's safety topics fit into.

### 14.2 Important points to remember

- Keep one centralized shared taxonomy rather than letting teams diverge.
- Update the taxonomy deliberately as new categories of concern emerge.
- The next lesson covers Model Guardrails the automated mechanisms enforcing these categories in practice.

### 14.3 Quick revision

Safety Taxonomy organizes safety concerns into clear shared categories giving every team a common language and a map for the rest of this module. The next lesson covers Model Guardrails the automated mechanisms enforcing these categories in practice.

