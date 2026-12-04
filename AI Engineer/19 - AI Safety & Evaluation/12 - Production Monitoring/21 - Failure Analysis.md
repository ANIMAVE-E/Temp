# Failure Analysis

*AI Engineer › AI Safety & Evaluation › Production Monitoring* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/failure-analysis

Stress Testing in the previous lesson found where the system breaks under load. Earlier lessons in this module collected failures from incidents and user reports and evaluations and adversarial tests. This final lesson of AI Safety & Evaluation covers Failure Analysis. It is the habit of reading those failures together and sorting them by root cause so that one fix removes a whole family of problems instead of one ticket at a time.

![Every failure discovered across this whole category incidents reports and tests failure analysis systematically studying them to extract real lasting lessons a continuously improving system that genuinely learns from every past mistake](../images/failure-analysis/1785975479312-682297784.png)

*This is exactly what failure analysis provides: systematically studying every failure discovered across this entire category to extract real lasting lessons.*

---

## 1. Introduction

### 1.1 What is it?

Failure Analysis is a structured review of failed cases from every source. Each failure is described in plain words and traced to a root cause and then given a category. The categories are counted and ranked. The few categories that cause most failures get systemic fixes and new tests.

For LLM systems this is often called error analysis. You read real traces of bad answers and write a short note on what went wrong. You then group similar notes into categories such as "retrieved an outdated document" or "tool called with a missing argument" or "answered in the wrong language". Those categories become the targets for fixes and for new evaluation checks.

### 1.2 Why does it exist?

Fixing failures one by one feels productive but often treats symptoms. Three tickets that say "wrong refund amount" and "old GST rate" and "cites a deleted page" look unrelated. Read together they all point to a knowledge base that is not refreshed. Patching the prompt three times will not fix that. Failure analysis exists to find such shared causes.

It also tells you which evaluation metrics to build. Generic metrics such as "helpfulness" rarely match what actually breaks in your product. The categories you find by reading failures are the checks worth automating.

### 1.3 Why should you learn it?

Experienced AI engineers say that reading your own failures is the highest return activity in building LLM products. It needs no special tools. It decides where the next sprint goes. It is also how you write a credible postmortem after an incident which every production team expects.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Air accident investigators do not stop at "pilot error". They ask why the error was possible. Was the checklist confusing? Was the warning light hard to see? Their reports lead to changes in design and training across the whole industry. That is why flying keeps getting safer.
> 
> Failure analysis brings the same thinking to an AI product. The question is never only "which answer was wrong" but "what in our system made this kind of wrong answer possible".

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech support bot had a busy quarter. The team closed 60 tickets about bad answers by editing the prompt or adding a special rule. The count of new tickets did not fall.
> 
> In a two hour review they read 50 failed traces and tagged each one. Forty percent traced back to policy documents that were last indexed months ago. One scheduled re-indexing job and a freshness check in the evaluation set removed most of the new tickets in the following month.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every earlier lesson in this module produces failures: drift and regressions and safety flags and incidents and user reports and attack results and stress test breaches. Without analysis they stay a long list of separate tickets. Failure analysis turns that list into a short ranked set of root causes with owners and fixes.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Root cause | The deepest cause that if fixed would stop this kind of failure from happening again |
| Contributing factor | Something that made the failure worse or more likely without being the main cause |
| Open coding | Writing a free text note on each failure before you have any categories |
| Axial coding | Grouping those notes into a small set of categories |
| Failure taxonomy | The agreed list of categories used to tag failures |
| Pareto analysis | Ranking categories by count to find the few that cause most failures |
| Blameless postmortem | A written review of an incident that focuses on systems and processes and not on blaming people |

### 3.2 Fundamental principles

- Read real data first. Look at actual traces with the prompt and retrieved context and tool calls and output before forming theories.
- Separate symptom from cause. "Wrong answer" is a symptom. "Retriever returned an outdated chunk because the index was stale" is a cause.
- Combine sources. A cause that shows up in incidents and user reports and evaluations is far more important than one seen in a single source.
- Be blameless. People hide failures when they fear blame. Ask what in the system allowed the mistake.
- Close the loop. Every important category gets a fix and an owner and a test that would catch it again.

![Stress Testing covered in the previous lesson finding one specific kind of weakness deliberately compared with Failure Analysis systematically studying every kind of failure discovered throughout this category](../images/failure-analysis/1785975481501-104426332.png)

*This comparison shows exactly how failure analysis closes this category by studying every failure type together not just one specific kind.*

### 3.3 Important components

- A failure inbox that collects cases from incidents and user reports and evaluations and adversarial and stress tests with links to full traces.
- A failure taxonomy that grows as new kinds of failure appear.
- A simple table or tool where each failure is tagged with category and root cause and source.
- A ranked summary and a list of actions with owners and due dates.
- Regression tests or evaluation cases added for each fixed category.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect a sample of failures from every source for a fixed period such as the last two weeks. Fifty to one hundred cases is usually enough to start.
> - Read each trace and write one or two lines on the first thing that went wrong. This is open coding.
> - Group similar notes into categories and name them clearly. This is axial coding.
> - For each category ask why until you reach a cause you can fix in the system. The five whys method is a simple way to do this.
> - Count the categories and note which sources each one appears in. Rank them.
> - Pick the top few and agree fixes and owners and add evaluation cases that catch each category.
> - Repeat the review regularly and check whether the fixed categories actually shrank.

### 4.2 Internal processing

The most useful rule is to tag the first failure in the chain. In a RAG agent one bad retrieval can cause a wrong tool call and then a wrong final answer. Tagging all three inflates the counts and hides the real cause. Tag the retrieval failure and note the rest as consequences.

Five whys works well here. The answer quoted an old GST rate. Why? The retrieved chunk was from an old circular. Why? The new circular was not in the index. Why? Indexing runs only when someone uploads manually. Why? No scheduled sync exists. The fix is a scheduled sync and a freshness check and not a prompt edit.

![Failures accumulate from incidents user reports and every testing method covered in this category each failure getting studied systematically for its real underlying root cause checking if a recurring pattern emerges across multiple seemingly unrelated failures a systemic issue getting identified and addressed at its true root if yes the specific failure still getting fixed and documented for future reference if no isolated case](../images/failure-analysis/1785975483286-86308674.png)

*This flow is exactly the practical process behind turning individual failures into systemic lasting lessons.*

### 4.3 Data flow

Incidents arrive from Incident Response with timelines. User reports arrive from User Reporting with screenshots and thumbs down. Evaluation failures come from Continuous Evaluation and Regression Detection. Attack results come from Adversarial Testing and breaches from Stress Testing. Traces from Tracing link each case to its full run. All of these land in one failure table which feeds the ranked summary and the action list. Fixed categories go back into golden datasets and test suites.

![Why failure analysis matters as the closing discipline of this entire category including every individual fix alone missing the chance to learn a broader systemic lesson turning every earlier topic in this category into a continuously improving system and closing the loop back to Continuous Evaluation and Responsible AI both covered much earlier in this category](../images/failure-analysis/1785975485332-471966321.png)

*Recognizing these benefits together is exactly why failure analysis serves as the fitting final discipline closing this entire category.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Failure sources feed one store keyed by trace id. A review tool shows each trace and lets reviewers tag category and root cause. A report ranks categories and shows trends across reviews. Actions go into the normal issue tracker and new evaluation cases go into the evaluation pipeline so the loop closes automatically.

![Failures from every source across this entire category feeding into one central analysis root cause analysis studying each failure and looking for recurring systemic patterns systemic issues getting addressed at their root isolated cases getting documented and fixed lessons feeding back into every earlier practice closing a continuous improvement loop](../images/failure-analysis/1785975487216-522232404.png)

*This end-to-end view is exactly how failure analysis closes the loop feeding lessons from every failure back into the practices covered throughout this category.*

### 5.2 Component interaction

- Incident Response and User Reporting and Human Feedback earlier in this module supply real world failures.
- Adversarial Testing and Stress Testing supply failures found on purpose.
- Tracing and Logging and Audit Trails supply the evidence needed to find root causes.
- Golden Datasets and Prompt Regression Testing in the Prompt Evaluation module receive new cases for each fixed category.
- This completes the AI Safety & Evaluation course. The next course is Security which starts with Authentication.

### 5.3 Scalability considerations

Humans cannot read every failure in a large product. Sample instead and stratify the sample so rare but serious sources such as safety incidents are always included. Once categories are stable an LLM judge or simple rules can pre-tag new failures for a human to confirm. Keep reading a fresh sample by hand because new failure types appear that the auto tagger does not know.

### 5.4 Where it fits in production

Run a short failure review every week or two and a deeper one each quarter. Run a full postmortem after every serious incident. Bring results into planning so the top categories get engineering time. Share the summary with product and support teams because they see the user side of the same failures.

---

## 6. Examples

### 6.1 Beginner example

A student exports 30 thumbs down answers from a small chatbot into a spreadsheet. They add a column "what went wrong" and fill it while reading. Then they add a "category" column and find that 12 cases are answers that ignore the uploaded file. That one category becomes the first thing to fix.

### 6.2 Intermediate example

A team reviews 80 failed agent runs from two weeks. They build a taxonomy of seven categories. The top three are bad tool arguments and stale documents and early stop before the task is complete. They tighten the tool schema and add a re-index job and add a completion check. Two weeks later they repeat the review and see the top categories fall by more than half.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Cloudflare publishes detailed public postmortems after major outages. They include a timeline and the root cause and the contributing factors and the specific changes the company will make. Several of them traced large outages to a configuration or rule change that was rolled out globally too fast. The follow ups changed the deployment process itself and not just the one bad rule. That is failure analysis at its best: fix the class of problem and not only the instance.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below takes failures from five sources that have already been tagged with a root cause. It ranks root causes by count and shows the cumulative share and which sources each cause appeared in. A cause seen at least twice and in at least two different sources is marked systemic. It uses only the standard library.

```python
from collections import Counter, defaultdict

failures = [
    {"id": "INC-101", "source": "incident", "symptom": "wrong refund amount", "root_cause": "stale_policy_docs"},
    {"id": "REP-311", "source": "user_report", "symptom": "old GST rate quoted", "root_cause": "stale_policy_docs"},
    {"id": "EVAL-27", "source": "eval", "symptom": "answer cites deleted page", "root_cause": "stale_policy_docs"},
    {"id": "STR-04", "source": "stress_test", "symptom": "timeouts at 18 rps", "root_cause": "no_queue_limit"},
    {"id": "INC-102", "source": "incident", "symptom": "tool called with empty order id", "root_cause": "weak_tool_schema"},
    {"id": "ADV-09", "source": "adversarial_test", "symptom": "base64 jailbreak passed", "root_cause": "guard_skips_decoding"},
    {"id": "REP-322", "source": "user_report", "symptom": "Hindi answer in English", "root_cause": "prompt_language_rule"},
    {"id": "EVAL-31", "source": "eval", "symptom": "refund tool skipped", "root_cause": "weak_tool_schema"},
    {"id": "REP-340", "source": "user_report", "symptom": "price from last quarter", "root_cause": "stale_policy_docs"},
    {"id": "INC-109", "source": "incident", "symptom": "slow replies at 9 PM peak", "root_cause": "no_queue_limit"},
]


def pareto(records):
    counts = Counter(r["root_cause"] for r in records)
    sources = defaultdict(set)
    for r in records:
        sources[r["root_cause"]].add(r["source"])
    total = len(records)
    running = 0
    rows = []
    for cause, count in counts.most_common():
        running += count
        rows.append((cause, count, running / total, sorted(sources[cause])))
    return rows


if __name__ == "__main__":
    print("root_cause             count  cumulative  seen_in")
    for cause, count, cumulative, seen in pareto(failures):
        systemic = "  SYSTEMIC" if count >= 2 and len(seen) >= 2 else ""
        print(f"{cause:<22} {count:>5}  {cumulative:>10.0%}  {', '.join(seen)}{systemic}")
```

Output:

```text
root_cause             count  cumulative  seen_in
stale_policy_docs          4         40%  eval, incident, user_report  SYSTEMIC
no_queue_limit             2         60%  incident, stress_test  SYSTEMIC
weak_tool_schema           2         80%  eval, incident  SYSTEMIC
guard_skips_decoding       1         90%  adversarial_test
prompt_language_rule       1        100%  user_report
```

### 7.2 Code explanation

- Each record keeps its id and source and a short symptom and the root cause found during review.
- Counter ranks causes by frequency and the running total gives the cumulative share for a Pareto view.
- sources tracks where each cause was seen. stale_policy_docs appears in incidents and user reports and evaluations which is strong evidence it is systemic.
- The top three causes explain 80 percent of failures so fixing them gives the biggest gain.
- The hard part in real life is the tagging. The code only works if root causes are written consistently from a shared taxonomy.

### 7.3 Best coding practices

- Store a trace id with every failure so reviewers can open the full run.
- Keep the taxonomy in version control with a short definition and example for each category.
- Record the source and date and model and prompt version for every failure so you can slice by release.
- Track whether each failure has a linked fix and test so the report shows open loops.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas is enough for most failure tables. Group by category and source and release to see trends.
- LLM observability platforms such as Langfuse and LangSmith and Arize Phoenix and Braintrust let you browse traces and add labels or annotations to failed runs.
- Clustering with sentence-transformers embeddings can suggest groups of similar failure notes when the volume is large.

### 8.2 Frameworks

Common methods include the five whys and the fishbone or Ishikawa diagram which groups causes into areas such as data and model and prompt and infrastructure and process. Blameless postmortem templates from the Google SRE book and from Atlassian give a standard structure for incident reviews.

### 8.3 Tools

A spreadsheet is a fine start. Teams later move to annotation queues inside their observability tool so reviewers tag traces where they read them. Incident management tools such as PagerDuty and incident.io hold postmortem documents and action items.

### 8.4 When to use each

Use a spreadsheet and manual reading when you are starting or when the product changed a lot. Use annotation queues once you review traces every week. Use clustering or an LLM tagger only after a human built the taxonomy and then check its tags by sampling. Use a full postmortem for every serious incident.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One systemic fix removes many future failures.
- Focuses engineering time on the categories that matter most to users.
- Gives product specific evaluation metrics instead of generic ones.
- Builds a culture where failures are shared openly and learned from.

### 9.2 Drawbacks

- Reading traces takes real human time from people who understand the product.
- Small samples can mislead so rare but severe causes need special attention.
- Inconsistent tagging between reviewers makes counts unreliable.

### 9.3 Trade-offs

A bigger sample gives more reliable rankings but costs more time. A detailed taxonomy captures nuance but reviewers disagree more. Most teams keep about five to ten categories and review a sample of fifty to one hundred cases at a time and refine as they go. Severity also matters. One safety failure can outrank twenty minor formatting ones.

### 9.4 Common mistakes

- Jumping to automated metrics before anyone has read real failures.
- Stopping at the symptom such as "hallucination" without asking why the model lacked the right information.
- Blaming a person instead of fixing the process that allowed the mistake.
- Writing action items with no owner or date so nothing changes.
- Never checking whether the fixed categories actually shrank.

---

## 10. Best Practices

### 10.1 Industry standards

The Google SRE book chapter on postmortem culture describes blameless postmortems with a timeline and root cause and action items. The NIST AI Risk Management Framework asks organisations to track and respond to AI incidents and errors as part of managing risk. For LLM products error analysis by reading traces and building a taxonomy is now standard advice from experienced practitioners.

### 10.2 Optimization techniques

Prioritise by count times severity and not count alone. Stratify the sample so each source is represented. Use two reviewers on a small overlap set to measure agreement and fix unclear category definitions.

### 10.3 Performance recommendations

Time box each review to a couple of hours and keep a steady rhythm. Track a small set of trend numbers such as the share of failures in the top category per release so leaders see whether fixes work.

---

## 11. Real Company Usage

### 11.1 Google

Google popularised blameless postmortems through its Site Reliability Engineering book which has a full chapter on postmortem culture and an example postmortem.

### 11.2 Cloudflare

Cloudflare publishes detailed public postmortems on its blog after major outages with root causes and planned changes.

### 11.3 Amazon Web Services

AWS publishes Post Event Summaries for major service events that explain the root cause and the steps taken to prevent a repeat.

### 11.4 Etsy

Etsy published a Debriefing Facilitation Guide that helped spread blameless incident reviews across the industry.

### 11.5 LLM practitioners

Evaluation teachers such as Hamel Husain and Shreya Shankar teach error analysis with open and axial coding of real traces as the first step before building any automated LLM evaluation.

### 11.6 Production architecture

A typical setup sends failures from incidents and reports and evaluations and tests into one store linked to traces. Reviewers tag them in an annotation queue each week. A dashboard ranks categories by count and severity. Each top category gets a fix and a new evaluation case so the same failure is caught automatically next time.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run a failure analysis on a RAG chatbot you built earlier in the course. Use thumbs down answers and failed evaluation cases and any errors from a small stress test.

### 12.2 Step-by-step implementation

1. Export at least 40 failed cases with prompt and retrieved context and answer.
2. Write a one line note on the first thing that went wrong for each case.
3. Group the notes into five to eight categories with clear names and definitions.
4. Ask five whys for the top three categories and write the root cause for each.
5. Load the table into the code above or pandas and rank the causes.
6. Make one fix for the top cause and add five evaluation cases for it. Re-run the evaluation and compare.

### 12.3 Production-ready approach

In production make the review a fixed meeting with a rotating facilitator. Store the taxonomy and results with the evaluation code. Link every action to a ticket. Check trends after each release. Write a blameless postmortem for every serious incident and add its root cause to the same table.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common problem is two teams using different words for the same cause so counts split and nothing looks big. Another is tagging every downstream symptom of one failure which inflates the wrong category. Fix both with a shared taxonomy and the first failure rule.

### 13.2 Debugging techniques

To confirm a suspected root cause try to reproduce it. Replay the trace with the cause removed such as a fresh index or a fixed tool schema. If the failure disappears the cause is confirmed. If it stays look further up the chain.

### 13.3 Monitoring

After a fix add a metric for that category if it can be detected automatically. For example track the share of answers citing documents older than the latest policy version. Watch it for a few weeks to be sure the fix holds.

### 13.4 Logging

Root causes can only be found if traces keep the prompt version and retrieved document ids and tool inputs and outputs and model version. Make sure logging captures these with personal data masked.

### 13.5 Security

Failure traces often contain personal data and sometimes successful attacks. Restrict who can read them and mask personal details before sharing summaries. Treat security related failures through your security incident process as well.

### 13.6 Cost optimization

A few hours of reading traces often saves weeks spent on the wrong fix. Systemic fixes also cut support tickets and repeat incidents which are expensive in staff time and user trust.

---

## 14. Summary

### 14.1 Key takeaways

- Failure analysis reads failures from every source together and finds shared root causes.
- Open coding then axial coding builds a taxonomy from real data.
- Pareto ranking shows the few causes behind most failures.
- Blameless reviews and closed loops with owners and tests make the learning stick.

### 14.2 Important points to remember

- Tag the first failure in the chain and not every symptom.
- Ask why until you reach something you can fix in the system.
- Weigh severity as well as count.
- This completes AI Safety & Evaluation. The next course is Security starting with Authentication.

### 14.3 Quick revision

Failure Analysis collects failures from incidents and reports and evaluations and tests. Reviewers read real traces and tag root causes from a shared taxonomy. Ranking shows which causes matter most. Each top cause gets a systemic fix and a new evaluation case. This closes AI Safety & Evaluation and the next course Security starts with Authentication.

