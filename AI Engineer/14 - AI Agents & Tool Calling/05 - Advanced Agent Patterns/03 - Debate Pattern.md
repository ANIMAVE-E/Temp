# Debate Pattern

*AI Engineer › AI Agents & Tool Calling › Advanced Agent Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/agent-patterns/debate-pattern

The previous topic the Evaluator-Optimizer Pattern used one evaluator to score and refine one generator's output through repeated revision. The Debate Pattern takes a different route to the same goal reliable output by putting two agents on opposing sides of a question and letting a judge weigh their arguments surfacing objections that a single generator working alone would never raise against itself.

![Two agents argue opposing positions on a question exchange rebuttals and a judge issues a final verdict](../images/debate-pattern/1785915289127-209674125.png)

*The debate pattern pits opposing agents against each other before a judge decides*

---

## 1. Introduction

### 1.1 What is it?

The debate pattern assigns two agents opposing positions on the same question has them exchange arguments and rebuttals over one or more rounds and then passes the full transcript to a judge agent that weighs both sides and produces a final reasoned verdict.

### 1.2 Why does it exist?

A single LLM asked for an opinion tends to commit to its first line of reasoning and rarely challenges itself hard enough to find the weak points. The debate pattern exists because forcing an explicit opposing argument surfaces objections edge cases and counterexamples that a lone agent would talk itself past.

### 1.3 Why should you learn it?

Debate is a useful technique for decisions where there is a real case for and against. It also appears in two research lines you will see cited often. One is AI safety via debate where two models argue so a weaker judge can tell which one is right. The other is multi-agent debate for reasoning where several model instances answer and then critique each other's answers. Results are promising but mixed. Debate helps on some tasks and costs several times more than one call so knowing when it pays off is as important as knowing how to build it.

---

## 2. Real-World Story and Problem It Solves

### 2.1 Real-life example

> 💡 **A loan approval assistant that missed risk factors**
> 
> A fintech company had a single LLM assess loan applications and recommend approval or denial. The model tended to focus on the strongest positive signal like a high credit score and underweight competing risk factors buried elsewhere in the application. They restructured the assessment as a debate one agent arguing for approval one arguing for denial with a judge weighing both arguments. The judge's verdicts caught risk factors the single-agent approach had been missing.

### 2.2 Business problem

> 💡 **High-stakes decisions need visible scrutiny not just an answer**
> 
> For decisions like content moderation financial risk or legal analysis a business often needs to show that a decision was actually scrutinized not just generated. A debate transcript with a judge's reasoning gives stakeholders something concrete to review rather than a single unexplained answer.

### 2.3 Why this concept is needed

> 💡 **Adversarial pressure improves reasoning quality**
> 
> When an agent has to defend a position against a genuine opposing argument it is forced to produce sharper more specific reasoning than when it is simply asked to state an opinion. The debate pattern manufactures that adversarial pressure deliberately instead of hoping a single agent stress tests itself.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Proponent | The agent arguing in favor of a position |
| Opponent | The agent arguing against that position |
| Rebuttal round | A cycle where each side responds to the other's most recent argument |
| Judge | The agent that reviews the full debate transcript and issues a final verdict |
| Transcript | The full record of arguments and rebuttals exchanged during the debate |
| Verdict | The judge's final decision along with the reasoning behind it |

### 3.2 Fundamental principles

The core principle is separation of advocacy from judgment. The proponent and opponent are each instructed to argue their assigned side as strongly as possible even if that side is not what they would otherwise conclude since the goal is to generate the strongest possible case on each side. The judge by contrast is instructed to remain neutral and only issue a verdict after seeing both sides argued at their strongest.

![A single unchallenged answer compared with a debate pattern that stress tests the question from both sides](../images/debate-pattern/1785915291107-201881279.png)

*A single agent answer versus a debate-tested conclusion*

### 3.3 Important components

- A proponent agent instructed to argue for a specific position
- An opponent agent instructed to argue against that position
- A rebuttal loop that lets each side respond to the other's strongest points
- A round limit that keeps the debate from running indefinitely
- A judge agent with clear evaluation criteria for weighing arguments
- A transcript log capturing every argument and rebuttal for review

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **How a debate actually plays out**
> 
> - A question or decision is posed to the system.
> - The proponent agent produces an opening argument in favor of one position.
> - The opponent agent produces an opening argument against that position.
> - Each side reads the other's argument and produces a rebuttal addressing its weakest points.
> - This rebuttal exchange repeats for a fixed number of rounds.
> - The full transcript of arguments and rebuttals is passed to a judge agent.
> - The judge weighs both sides against explicit criteria and issues a final verdict with reasoning.

### 4.2 Internal processing

Internally each debate turn is a separate LLM call with a system prompt instructing it to argue one specific side and to directly address the opposing side's most recent points. The judge's call is structurally different its prompt explicitly forbids taking a side during the debate and instructs it to only evaluate after both sides have finished.

![A proponent and opponent exchange rebuttals over several rounds before a judge reviews the full transcript and issues a verdict](../images/debate-pattern/1785915292792-174610515.png)

*Step by step flow through a debate pattern run*

### 4.3 Data flow

Data flows through three roles in this pattern. The proponent and opponent each turn the question into an argument and each round's argument becomes input to the next round's rebuttal. Once rounds are complete the full accumulated transcript becomes the input the judge turns into a final verdict.

![The debate pattern breaks down into a proponent an opponent and a judge](../images/debate-pattern/1785915294465-658611025.png)

*The three core roles in the debate pattern*

---

## 5. Architecture and System Design

### 5.1 Architecture diagram

In production a request usually passes through the router from earlier in this module. Only questions flagged as contested or high stakes go to the debate. A proponent and opponent agent then argue the question. Both may use tool calls to fetch evidence such as a credit bureau report or the exact policy text. A judge agent reviews the transcript and produces a structured verdict that is logged alongside the full debate for auditability. Low confidence verdicts go to a human reviewer.

![A client request passes through an evaluator-optimizer stage into a debate between a proponent and opponent agent judged by a separate agent](../images/debate-pattern/1785915295991-855059310.png)

*End to end architecture of a debate-based agent system*

### 5.2 Component interaction

- The controller sets up shared state holding the question the evidence and an empty transcript.
- Each round the proponent reads the transcript and adds its argument. The opponent then reads the updated transcript and must answer the proponent's latest point.
- Debaters can call tools to fetch evidence. Arguments that cite retrieved evidence are easier for the judge to verify than bare claims.
- After the last round the controller sends the transcript to the judge with a fixed rubric. The judge returns a structured verdict with the winning side the deciding criterion and its reasoning.
- The controller stores the transcript and verdict and routes low confidence or split verdicts to a human.

### 5.3 Scalability considerations

A debate with several rebuttal rounds costs multiple LLM calls per question so this pattern scales more expensively than a single generation call. Limiting the round count and reserving debate for genuinely high-stakes or contestable questions rather than every request keeps cost manageable.

### 5.4 Where it fits in production

Debate typically sits at decision points where the cost of a wrong or one-sided answer is high enough to justify the extra compute content moderation edge cases financial risk assessments and contested factual claims are common places it shows up.

---

## 6. Examples

### 6.1 Beginner example

A beginner example debates a simple factual claim. One side argues the claim is true and the other argues it is false with a single turn each. The judge prefers the side that gave a checkable example. Plain functions stand in for LLM calls.

```python
claim = "Python lists can hold items of different types"

def argue_true(claim):
    return "True: [1, 'a', 2.5] is a valid list and type([1, 'a']) is list."

def argue_false(claim):
    return "False: lists should hold one type to stay clean."

def judge(arg_true, arg_false):
    has_evidence = {"true": "[" in arg_true, "false": "[" in arg_false}
    winner = "true" if has_evidence["true"] and not has_evidence["false"] else "undecided"
    return f"Verdict: claim is {winner} because only that side gave a checkable example"

a, b = argue_true(claim), argue_false(claim)
print(a)
print(b)
print(judge(a, b))
```

Output:

```text
True: [1, 'a', 2.5] is a valid list and type([1, 'a']) is list.
False: lists should hold one type to stay clean.
Verdict: claim is true because only that side gave a checkable example
```

### 6.2 Intermediate example

An intermediate example debates whether a piece of user content violates a moderation policy. It runs two rebuttal rounds and the judge must cite which specific policy clause decided the case. This version uses the OpenAI Responses API and a pydantic model for the verdict. It needs an OPENAI_API_KEY to run.

```python
from openai import OpenAI
from pydantic import BaseModel

client = OpenAI()
MODEL = "gpt-5-mini"

POLICY = """C1. No threats of violence against a person.
C2. No sharing of another person's phone number or address.
C3. Strong criticism of products or public figures is allowed."""


class Verdict(BaseModel):
    violates: bool
    clause: str
    reasoning: str


def argue(side, post, transcript):
    stance = "the post VIOLATES the policy" if side == "prosecution" else "the post does NOT violate the policy"
    response = client.responses.create(
        model=MODEL,
        instructions=f"You argue that {stance}. Quote the post and cite clause ids. Answer the other side's latest point directly. Max 80 words.",
        input=f"Policy:\n{POLICY}\n\nPost:\n{post}\n\nDebate so far:\n{transcript or 'none'}",
    )
    return response.output_text


def judge(post, transcript):
    response = client.responses.parse(
        model=MODEL,
        instructions="You are a neutral moderator. Decide only from the policy and the arguments. Ignore which side spoke first or wrote more.",
        input=f"Policy:\n{POLICY}\n\nPost:\n{post}\n\nDebate:\n{transcript}",
        text_format=Verdict,
    )
    return response.output_parsed


def debate(post, rounds=2):
    transcript = ""
    for _ in range(rounds):
        for side in ("prosecution", "defence"):
            transcript += f"\n[{side}] {argue(side, post, transcript)}"
    return judge(post, transcript), transcript


if __name__ == "__main__":
    verdict, transcript = debate("This phone's battery is a joke. The company should be ashamed.")
    print(transcript)
    print(verdict)
```

Notice two details. Each debater gets the whole transcript so it can answer the other side. The judge is told to ignore order and length because LLM judges are known to favour the first answer they see and longer answers.

### 6.3 Real-world production example

> 💡 **Contested financial risk assessment**
> 
> A lending platform runs a debate between an approval-arguing agent and a denial-arguing agent for loan applications that fall in an ambiguous risk band. A judge agent reviews the full argument transcript and issues a recommendation with explicit reasoning that is stored alongside the application for compliance review. A human credit officer still makes the final call on these cases. The debate gives the officer a balanced summary of both sides instead of a single unexplained score.

---

## 7. Code Implementation

### 7.1 Complete implementation

This version runs without an API key. Each side picks its strongest unused piece of evidence and answers the other side's latest point. The judge scores arguments against a weighted rubric instead of counting turns.

```python
APPLICATION = {
    "credit_score": 780,
    "monthly_income": 90000,
    "existing_emi": 52000,
    "years_in_job": 0.5,
    "loan_emi": 18000,
}

RUBRIC_WEIGHTS = {
    "repayment capacity": 3,
    "credit history": 2,
    "income stability": 2,
}


def evidence(app):
    emi_ratio = (app["existing_emi"] + app["loan_emi"]) / app["monthly_income"]
    return [
        ("for", "credit history", 2, f"credit score {app['credit_score']} shows years of on time payments"),
        ("for", "income stability", 1, f"income of Rs {app['monthly_income']} a month is well above the minimum"),
        ("against", "repayment capacity", 3, f"total EMIs would take {emi_ratio:.0%} of income which is above a 50% limit"),
        ("against", "income stability", 2, f"only {app['years_in_job']} years in the current job"),
    ]


class Debate:
    def __init__(self, app, rounds=2):
        self.points = evidence(app)
        self.rounds = rounds

    def argue(self, side, transcript):
        used = {t["claim"] for t in transcript}
        mine = [p for p in self.points if p[0] == side and p[3] not in used]
        if not mine:
            return None
        _, criterion, strength, claim = max(mine, key=lambda p: p[2])
        rival = [t for t in transcript if t["side"] != side]
        reply_to = rival[-1]["criterion"] if rival else None
        return {"side": side, "criterion": criterion, "strength": strength, "claim": claim, "rebuts": reply_to}

    def judge(self, transcript):
        totals = {"for": 0, "against": 0}
        for turn in transcript:
            totals[turn["side"]] += turn["strength"] * RUBRIC_WEIGHTS[turn["criterion"]]
        verdict = "approve" if totals["for"] > totals["against"] else "refer to credit officer"
        return verdict, totals

    def run(self):
        transcript = []
        for _ in range(self.rounds):
            for side in ("for", "against"):
                turn = self.argue(side, transcript)
                if turn:
                    transcript.append(turn)
        verdict, totals = self.judge(transcript)
        return verdict, totals, transcript


if __name__ == "__main__":
    verdict, totals, transcript = Debate(APPLICATION).run()
    for turn in transcript:
        print(f"{turn['side']:>7}: {turn['claim']} (rebuts: {turn['rebuts']})")
    print(f"scores: {totals}")
    print(f"verdict: {verdict}")
```

Output:

```text
for: credit score 780 shows years of on time payments (rebuts: None)
against: total EMIs would take 78% of income which is above a 50% limit (rebuts: credit history)
    for: income of Rs 90000 a month is well above the minimum (rebuts: repayment capacity)
against: only 0.5 years in the current job (rebuts: income stability)
scores: {'for': 6, 'against': 13}
verdict: refer to credit officer
```

### 7.2 Code explanation

- evidence turns the application into labelled points for each side. In a real system the debaters would gather these with tool calls.
- argue picks the side's strongest point not yet used and records which criterion of the rival it is answering. An LLM debater would write this as a rebuttal paragraph.
- run alternates the two sides for the configured number of rounds and builds a transcript.
- judge weighs each argument by its strength and the rubric weight of its criterion. Repayment capacity counts most so one strong point against can outweigh two weaker points for.
- The verdict refers the case to a human instead of denying it outright which is how debate is usually used for high stakes decisions.
- Keeping the full transcript in the return value supports later review and auditing of how the verdict was reached.

### 7.3 Best coding practices

- Give the proponent and opponent clearly separate system prompts so they do not converge to the same position
- Cap the number of rebuttal rounds to avoid runaway cost on hard-to-resolve questions
- Keep the judge's prompt strictly neutral and give it explicit criteria for weighing arguments
- Always store the full transcript not just the verdict for later auditing
- Test the debate with questions where you know which side has the stronger case to sanity check the judge

---

## 8. Libraries and Ecosystem

### 8.1 Popular libraries

- AutoGen whose documentation includes a multi-agent debate design pattern. Microsoft now points new projects to the Microsoft Agent Framework which supports the same group chat style
- CrewAI for assigning distinct roles like proponent opponent and judge to separate agents
- LangGraph for modeling the rebuttal loop and judge step as an explicit graph with clear state transitions

### 8.2 Frameworks

- Multi-agent orchestration frameworks in general since debate requires coordinating several distinct agent roles
- Evaluation frameworks that support pairwise comparison that share the same weigh-two-options structure as a debate judge

### 8.3 Tools

- Tracing tools like LangSmith or Langfuse to visualize a full debate transcript across rounds
- Structured output libraries to keep judge verdicts in a consistent parseable format

### 8.4 When to use each

Use a plain custom loop like the one above for a small number of well-defined debate scenarios. Reach for a multi-agent framework like AutoGen or CrewAI once you need several concurrent debates with different role configurations. Use a graph framework like LangGraph when the number of rounds or the judge's next step needs to depend on how the debate is going rather than a fixed round count.

---

## 9. Advantages and Limitations

### 9.1 Benefits

- Surfaces counterarguments and edge cases a single agent would not raise against its own reasoning
- Produces a transcript that gives stakeholders visibility into how a decision was reached
- Reduces one-sided reasoning on genuinely contestable questions
- Works well as a check on high-stakes decisions before they are finalized

### 9.2 Drawbacks

- Costs multiple LLM calls per question several times more than a single generation call
- A weak judge can still produce a poor verdict even with strong arguments on both sides
- LLM judges can be swayed by the more persuasive or longer argument even when it is wrong
- Pro and con debate adds little for questions with one objectively checkable answer. There a test a calculator or sampling several answers and voting is usually cheaper

### 9.3 Trade-offs

Debate trades significant extra cost and latency for stronger more scrutinized conclusions on contestable questions. It is overkill for straightforward factual lookups but valuable for decisions where getting it wrong is expensive and both sides have a real case to make.

### 9.4 Common mistakes

- Using pro and con debate on questions that a direct check could settle wasting compute on manufactured disagreement
- Letting the judge see arguments as they are produced instead of only after the debate concludes biasing its verdict
- Always presenting the same side first so the judge's position bias quietly favours it
- Not capping rebuttal rounds letting a stubborn debate run far longer than useful
- Writing a judge prompt without explicit weighing criteria producing inconsistent verdicts

---

## 10. Best Practices

### 10.1 Industry standards

Teams typically reserve debate for a defined set of high-stakes decision types keep the judge's evaluation criteria explicit and versioned and log full transcripts for compliance and later review.

### 10.2 Optimization techniques

- Cap rounds at two or three most of the value comes from the first rebuttal exchange
- Use a cheaper model for proponent and opponent reserving a stronger model for the judge
- Skip debate entirely for questions a simpler upstream check can already resolve confidently

### 10.3 Performance recommendations

- Keep each argument concise long rambling arguments make the judge's job harder not easier
- Give the judge a structured format to fill in rather than free-form prose for more consistent verdicts
- Run the judge twice with the sides in swapped order and treat a changed verdict as low confidence
- Periodically review judge verdicts against human judgment to catch systematic judging biases

---

## 11. Real Company Usage

### 11.1 Google DeepMind

Researchers at Google DeepMind have published work on debate for scalable oversight. Examples include the 2023 paper Scalable AI safety via doubly-efficient debate and a 2024 study on weaker models judging debates between stronger ones. The goal is to let a less capable judge supervise a more capable system.

### 11.2 OpenAI

The idea of debate as an alignment technique was introduced in the 2018 paper AI safety via debate by Geoffrey Irving Paul Christiano and Dario Amodei written while they were at OpenAI. Two agents argue and a human judge decides which side told the truth.

### 11.3 Anthropic

Anthropic researchers co-authored the 2024 paper Debating with More Persuasive LLMs Leads to More Truthful Answers. It found that both non-expert models and humans answered reading comprehension questions more accurately when they judged a debate between two expert models than when they had no debate to judge.

### 11.4 MIT and Google Brain

The 2023 paper Improving Factuality and Reasoning in Language Models through Multiagent Debate by Du and others showed that letting several model instances answer then read and critique each other over a few rounds improved accuracy on maths and factual questions. This is the cooperative form of debate that does not need fixed pro and con sides.

### 11.5 Microsoft AutoGen

Microsoft's open source AutoGen framework documents multi-agent debate as one of its design patterns. Solver agents exchange answers with their neighbours over several rounds and an aggregator collects the final answers.

### 11.6 A word of caution

Not every study is positive. The 2024 paper Should we be going MAD? A Look at Multi-Agent Debate Strategies for LLMs found that debate did not reliably beat simpler methods such as sampling several answers and voting unless it was carefully tuned. Measure debate against a cheaper baseline on your own data before adopting it.

### 11.7 Production architecture

Across this work debate shows up mainly as a research and safety technique for scrutinising hard contested questions. Production systems borrow the same shape with opposing arguments followed by an independent judgement and reserve it for the cases where a wrong answer is expensive.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a content moderation debate system. Given a piece of user-submitted text and a moderation policy have one agent argue the content violates the policy and another argue it does not then have a judge issue a final decision citing the specific policy clause.

### 12.2 Step-by-step implementation

1. Write a proponent prompt that argues the content violates the policy citing specific text
2. Write an opponent prompt that argues the content does not violate the policy
3. Run two rebuttal rounds where each side responds to the other's strongest point
4. Write a judge prompt with explicit instructions to cite the policy clause behind its verdict
5. Log the full transcript and verdict for every moderation decision
6. Test with content deliberately chosen to be ambiguous under the policy

### 12.3 Production-ready approach

For production route only ambiguous cases into full debate use a fast upstream classifier to filter obvious violations and obvious non-violations cap rounds at two and store every transcript for compliance review and periodic audits of judge consistency.

---

## 13. Production Tips and Debugging

### 13.1 Common bugs

- Proponent and opponent converging to similar positions instead of genuinely opposing arguments
- Judge issuing verdicts that ignore the stronger argument especially when prompts lack clear criteria
- Rebuttal rounds repeating the same points instead of directly addressing the other side's latest argument

### 13.2 Debugging techniques

- Read full transcripts manually on a sample of debates to check both sides are actually arguing distinct positions
- Test the judge in isolation against hand-written transcripts with a known correct verdict
- Track how often the judge's verdict matches human review on a labeled sample of past decisions

### 13.3 Monitoring

Track verdict distribution average rounds per debate and agreement rate with human review where available. A shift in verdict distribution after a prompt change is worth investigating before it reaches production traffic.

### 13.4 Logging

Log the question every argument and rebuttal in order the judge's full reasoning and the final verdict so any decision can be fully reconstructed and reviewed later.

### 13.5 Security

Be careful that neither the proponent nor opponent agent can be steered by adversarial input in the original question into arguing something harmful under the guise of just doing its assigned job keep guardrails active on both sides of the debate not just the judge.

### 13.6 Cost optimization

Reserve debate for questions that genuinely need it use a cheap upstream filter to route obvious cases around the full debate loop and cap rounds tightly since most of the useful disagreement surfaces in the first exchange.

---

## 14. Summary

### 14.1 Key takeaways

- The debate pattern pits two agents against each other on opposing sides of a question before a judge decides
- Adversarial argument surfaces objections a single agent would not raise against its own reasoning
- It is best reserved for genuinely contestable high-stakes questions given its extra cost

### 14.2 Important points to remember

- Keep the judge strictly neutral and give it explicit weighing criteria
- Cap rebuttal rounds most value comes from the first exchange
- Next up is the Critic Pattern a lighter weight alternative that uses one dedicated critic agent instead of a full two-sided debate

### 14.3 Quick revision

The debate pattern improves reasoning quality on contestable questions by forcing two agents to argue opposing sides before a neutral judge weighs both arguments and issues a verdict. It costs more than a single generation call but catches blind spots a lone agent would miss. Next we look at the Critic Pattern that achieves a similar scrutiny effect with a single dedicated critic agent instead of a full opposing debate.

![This lesson was the Debate Pattern the next lesson is the Critic Pattern](../images/debate-pattern/1785915298075-632539848.png)

*Continue to the next lesson the Critic Pattern*

