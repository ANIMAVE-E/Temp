# Risk Assessment

*AI Engineer › AI Safety & Evaluation › Safety Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/risk-assessment

Responsible AI covered in the previous lesson established the organization-wide policy and review process. This lesson covers Risk Assessment the concrete step of identifying and weighing specific risks for one product before it launches.

![A new AI feature about to launch to real users risk assessment identifying what could go wrong and how badly before launch a clear prioritized list of risks to fix or accept knowingly](../images/risk-assessment/1785967190268-384796085.png)

*This is exactly what risk assessment provides: a clear specific picture of what could go wrong before a product reaches real users.*

---

## 1. Introduction

### 1.1 What is it?

Risk Assessment identifies the specific things that could go wrong with an AI product and rates each one by how likely it is and how severe the damage would be. The output is a risk register: a table of risks with a score and a decision for each one. The decision is to mitigate the risk or to monitor it or to accept it knowingly. For an LLM feature the risks are things like made up answers and prompt injection and leaking personal data and biased replies and the model taking an action it should not take.

### 1.2 Why does it exist?

Responsible AI covered in the previous lesson sets up the organization-wide review process. Risk Assessment exists as the specific concrete step inside that process identifying exactly what risks a particular product carries.

### 1.3 Why should you learn it?

Vague worry about a product is hard to act on. Risk assessment turns that worry into a prioritised list a team can fix before launch. It also gives the Responsible AI review real evidence. When something goes wrong later the register shows whether the risk was known and what was done about it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Before a bridge opens to traffic engineers assess specific risks like structural weak points and traffic load rating each by likelihood and severity. Risk assessment for an AI product follows that same structured approach.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team was building a support assistant that could read customer emails and issue refunds through a tool. Everyone felt uneasy but nobody could say why. A one hour risk assessment found three concrete risks. A customer email could contain hidden instructions telling the bot to issue a refund. The bot could invent a refund policy. The bot could show one customer another customer's order. The team removed direct refund access and added a human approval step and grounded answers in the real policy document. The third risk was fixed with per user data access checks before launch.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Responsible AI covered in the previous lesson provides the overall review process. Risk Assessment is needed as the specific technique that makes that review substantive rather than just a formality.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Likelihood | How probable it is that a specific risk actually occurs usually scored 1 to 5 |
| Severity | How much damage a risk would cause if it did occur usually scored 1 to 5 |
| Risk score | Likelihood multiplied by severity used to rank risks |
| Risk register | A table listing every risk with its score and owner and decision |
| Mitigation | Action taken to reduce a risk's likelihood or severity |
| Residual risk | The risk that remains after mitigation is applied |
| Risk appetite | How much risk the organisation is willing to accept for a given product |

### 3.2 Fundamental principles

A simple likelihood times severity matrix ranks risks well but it has one known weakness. A rare but catastrophic risk gets a low score. Leaking one customer's bank details might be unlikely yet the damage is huge. Most teams add a rule that any risk with the highest severity must be mitigated whatever its score. Scores are also re-checked after mitigation so the team knows the residual risk it is accepting.

![Responsible AI covered in the previous lesson being the organization-wide policy and review process compared with Risk Assessment being the specific step of identifying and weighing concrete risks for one product](../images/risk-assessment/1785967192643-520483040.png)

*This comparison shows exactly how risk assessment fits as one concrete step inside the broader responsible AI process.*

### 3.3 Important components

- Risk identification: listing what could go wrong using a checklist such as the OWASP Top 10 for LLM Applications plus product specific risks.
- Likelihood: how probable a specific risk is given who uses the product and how.
- Severity: how much damage the risk would cause to users or the business or third parties.
- Mitigation: the action taken to reduce a risk before launch with an owner and a deadline.
- Residual risk and sign off: what risk remains and who formally accepted it.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Describe the feature: its users and data and tools and what decisions its output affects.
> - List risks using a standard checklist and a brainstorm with engineering and product and support and legal.
> - Rate each risk by likelihood and severity on a fixed 1 to 5 scale.
> - Decide for each risk: mitigate or monitor or accept. Always mitigate critical severity risks.
> - Re-score after mitigation and record the residual risk and who accepted it.

### 4.2 Internal processing

Each risk goes through the same scoring logic. Likelihood and severity are multiplied into a score. Scores above a threshold need mitigation before launch. Medium scores are accepted but watched in production. Low scores are accepted and noted. A severity override sends any catastrophic risk to mitigation even when its likelihood is low. The thresholds should come from your Responsible AI policy so every team uses the same ones.

![Potential risks for a specific product get brainstormed deliberately each risk getting rated by likelihood and by how severe the damage would be checking if the combined likelihood and severity is above an acceptable threshold mitigate the risk before launch or decide not to launch at all if yes accept the risk knowingly and proceed toward launch if no](../images/risk-assessment/1785967194891-354626744.png)

*This flow is exactly the practical process behind turning a vague worry into a clear launch decision.*

### 4.3 Data flow

Inputs flow in from several places: the feature design and the data it uses and the tools it can call and past incidents from similar products. The assessment produces a risk register. The register flows into the Responsible AI review as evidence and into the engineering backlog as mitigation tasks. After launch monitoring data flows back to update likelihood scores with real numbers instead of guesses.

![Why risk assessment matters before any real launch decision including surfacing risks early while they are still cheap and easy to fix turning vague worry into a specific prioritized list of concrete issues and feeding directly into the Responsible AI review covered in the previous lesson](../images/risk-assessment/1785967197309-785750519.png)

*Recognizing these benefits together is exactly why risk assessment runs as a required step before any real launch decision.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A product nearing launch gets assessed for risk systematically and each identified risk gets scored by likelihood and severity. High-scoring risks get flagged for mitigation before launch proceeds and remaining accepted risks get documented clearly for future reference.

![A product nearing launch getting assessed for risk systematically each identified risk getting scored by likelihood and severity high-scoring risks getting flagged for mitigation before launch proceeds remaining accepted risks getting documented clearly for future reference](../images/risk-assessment/1785967199098-145114984.png)

*This end-to-end view is exactly how risk assessment turns a launch decision into a documented deliberate choice.*

### 5.2 Component interaction

- It provides the evidence for the Responsible AI review from the previous lesson.
- The next lesson covers Safety Policies which turn common risk findings into written rules.
- Safety Taxonomy later in this module gives consistent categories for naming risks.
- Guardrails at the end of this module are common mitigations for risks found here.

### 5.3 Scalability considerations

Risk assessment can scale from a quick checklist for a small feature to a deep multi-week process for a major high-stakes launch.

### 5.4 Where it fits in production

Risk assessment runs before launch as a required input into the broader responsible AI review process.

---

## 6. Examples

### 6.1 Beginner example

A team building an internal meeting notes summariser lists three risks: wrong action items and leaking confidential notes to the wrong person and slow responses. Each gets a likelihood and severity from 1 to 5 and only the leak needs a mitigation before launch.

### 6.2 Intermediate example

A team building a customer facing assistant with tool access works through the OWASP Top 10 for LLM Applications. It scores a dozen risks and finds prompt injection and excessive agency and sensitive information disclosure at the top. It mitigates those three before launch and puts the rest under monitoring.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Before major model releases labs such as OpenAI and Anthropic and Google DeepMind run structured risk evaluations and publish summaries in system cards. These cover risks such as harmful content and cyber misuse and biological misuse and autonomy. Their published frameworks such as the Anthropic Responsible Scaling Policy and the OpenAI Preparedness Framework and the Google DeepMind Frontier Safety Framework set thresholds that trigger extra safeguards. Product teams use the same idea at a smaller scale for their own features.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small risk register for a support assistant. It scores each risk and applies a severity override for critical risks and prints a decision and plan for each one.

```python
from dataclasses import dataclass


@dataclass
class Risk:
    name: str
    likelihood: int
    severity: int
    mitigation: str = ""

    @property
    def score(self):
        return self.likelihood * self.severity


def decide(risk, threshold=10):
    if risk.severity == 5:
        return "MITIGATE (critical severity)"
    if risk.score >= threshold:
        return "MITIGATE"
    if risk.score >= 5:
        return "MONITOR"
    return "ACCEPT"


if __name__ == "__main__":
    register = [
        Risk("hallucinated refund policy", 4, 3, "ground answers in policy docs"),
        Risk("prompt injection via pasted email", 3, 4, "input guardrail and no tool access"),
        Risk("leaks another user's order details", 1, 5, "strict per user data access"),
        Risk("replies in wrong language", 3, 2),
        Risk("slow reply at peak hours", 2, 1),
    ]
    for r in sorted(register, key=lambda r: (r.severity == 5, r.score), reverse=True):
        decision = decide(r)
        print(f"{r.name:<36} L={r.likelihood} S={r.severity} score={r.score:<3} {decision}")
        if decision.startswith("MITIGATE"):
            print(f"    plan: {r.mitigation or 'NO PLAN YET'}")

```

Running it prints this output:

```text
leaks another user's order details   L=1 S=5 score=5   MITIGATE (critical severity)
    plan: strict per user data access
hallucinated refund policy           L=4 S=3 score=12  MITIGATE
    plan: ground answers in policy docs
prompt injection via pasted email    L=3 S=4 score=12  MITIGATE
    plan: input guardrail and no tool access
replies in wrong language            L=3 S=2 score=6   MONITOR
slow reply at peak hours             L=2 S=1 score=2   ACCEPT

```

### 7.2 Code explanation

- Risk is a dataclass holding the name and likelihood and severity and mitigation plan for one entry in the register.
- score multiplies likelihood by severity on a 1 to 5 scale so scores range from 1 to 25.
- decide applies the severity override first so the data leak is mitigated even though its score is only 5.
- Risks scoring 10 or more are mitigated and scores from 5 to 9 are monitored and the rest are accepted.
- The list is sorted so critical and high scoring risks appear first which is how a review would read it.

### 7.3 Best coding practices

- Score risks consistently using the same likelihood and severity scale every time.
- Always add a severity override so rare catastrophic risks are not ignored.
- Store the register as data in version control next to the feature so it changes with the code.
- Document every accepted unmitigated risk clearly with the person who accepted it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The OWASP Top 10 for LLM Applications is a widely used checklist of LLM risks such as prompt injection and sensitive information disclosure and excessive agency.
- MITRE ATLAS is a knowledge base of real attack techniques against AI systems useful for security risk brainstorming.
- Safety Taxonomy later in this module helps name risk categories consistently across assessments.

### 8.2 Frameworks

The NIST AI Risk Management Framework and its Generative AI Profile describe risks specific to generative AI such as confabulation and data privacy and information security and harmful bias. ISO/IEC 23894 gives guidance on AI risk management. The EU AI Act sorts whole systems into risk levels which decides how strict the legal duties are.

### 8.3 Tools

A spreadsheet or a simple data file is enough for most risk registers. Audit Trails from the LLMOps module help store assessment decisions for future accountability.

### 8.4 When to use each

Use the OWASP list and MITRE ATLAS for security risks. Use NIST and your safety taxonomy for broader harm risks. Use the Responsible AI review from the previous lesson to sign off on the final register.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Surfaces risks early while they are still cheap and easy to fix.
- Turns vague worry into a specific prioritised list of concrete issues.
- Gives a documented record of which risks were accepted and by whom.
- Directs engineering effort to the mitigations that matter most.

### 9.2 Drawbacks

- A risk assessment can only catch risks the team actually thought to consider.
- Scoring likelihood and severity involves subjective judgment especially before launch when no data exists.
- A simple multiplied score can hide rare catastrophic risks without a severity override.

### 9.3 Trade-offs

Risk assessment trades some upfront time and effort for real clarity and confidence in a launch decision.

### 9.4 Common mistakes

- Skipping risk assessment for smaller features where hidden risks can still cause real harm.
- Scoring risks inconsistently across different reviewers or teams.
- Treating the register as done after launch instead of updating it with real incident data.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a documented risk register for every significant launch scaled to the size of the launch with a fixed scoring scale and a severity override. Public checklists like the OWASP Top 10 for LLM Applications are often the starting point.

### 10.2 Optimization techniques

Use a consistent scoring scale across teams so risk levels can be compared fairly across different products.

### 10.3 Performance recommendations

Focus the deepest risk assessment effort on the highest-stakes most user-facing launches.

---

## 11. Real World Practice

### 11.1 OWASP Top 10 for LLM Applications

OWASP maintains a Top 10 list of the most critical risks for LLM applications. It includes prompt injection and sensitive information disclosure and improper output handling and excessive agency and misinformation. Many teams use it as their starting risk checklist.

### 11.2 NIST Generative AI Profile

NIST published a Generative AI Profile for its AI Risk Management Framework in 2024. It lists risks particular to generative AI and suggests actions for each one.

### 11.3 MITRE ATLAS

MITRE ATLAS catalogues tactics and techniques that attackers use against AI systems based on real cases. Security teams use it to brainstorm threats during risk assessment.

### 11.4 Frontier lab frameworks

Anthropic and OpenAI and Google DeepMind publish frontier safety frameworks that define risk thresholds for new models and the safeguards required when a model crosses them.

### 11.5 System cards

Model providers publish system cards with new model releases that summarise their risk evaluations and the mitigations applied before release.

### 11.6 EU AI Act risk levels

The EU AI Act classifies AI systems into levels from prohibited to high risk to limited and minimal risk. A product team's own assessment helps decide which level a feature falls into and which legal duties apply.

### 11.7 Production architecture

A typical production setup keeps a risk register for each AI feature. High scoring risks become tickets with owners. The register is attached to the Responsible AI review and updated after incidents.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a risk register for a customer support assistant that can read order details and create return requests.

### 12.2 Step-by-step implementation

1. Describe the users and data and tools and decisions of the feature.
2. List at least eight risks using the OWASP Top 10 for LLM Applications plus your own ideas.
3. Score each risk by likelihood and severity on a 1 to 5 scale and apply a severity override.
4. Propose a mitigation with an owner for each flagged risk and re-score the residual risk.

### 12.3 Production-ready approach

A production-ready approach runs a documented risk assessment for every significant launch and requires flagged risks to be mitigated before proceeding.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a risk assessment that only considers obvious familiar risks while missing less obvious but equally serious ones.

### 13.2 Debugging techniques

When an incident occurs in production check whether it was identified during risk assessment and if not why it was missed.

### 13.3 Monitoring

Track which assessed risks actually materialize over time improving the accuracy of future likelihood scoring.

### 13.4 Logging

Log every risk identified during assessment along with its score and final mitigation decision.

### 13.5 Security

Security risks such as prompt injection and data leakage and excessive agency deserve explicit rows in every register. Security Testing from the Prompt Security module shows how to test them.

### 13.6 Cost optimization

Catching a high-severity risk during assessment is far cheaper than handling the fallout after it materializes in production.

---

## 14. Summary

### 14.1 Key takeaways

- Risk Assessment identifies specific risks for a product and rates each by likelihood and severity.
- It produces a risk register with a decision for every risk: mitigate or monitor or accept.
- Critical severity risks need mitigation even when they seem unlikely.
- It feeds directly into the Responsible AI review from the previous lesson.

### 14.2 Important points to remember

- Score risks consistently using the same scale across teams.
- Document every accepted unmitigated risk clearly.
- The next lesson covers Safety Policies the documented rules that risk assessment findings feed into.

### 14.3 Quick revision

Risk Assessment identifies specific risks for a product and rates each by likelihood and severity turning vague worry into a clear actionable list. The next lesson covers Safety Policies the documented rules that risk assessment findings feed into.

