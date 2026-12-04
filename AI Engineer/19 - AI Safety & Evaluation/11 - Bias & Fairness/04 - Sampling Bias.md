# Sampling Bias

*AI Engineer › AI Safety & Evaluation › Bias & Fairness* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/sampling-bias

The previous lesson on Dataset Bias showed that skewed data teaches a model unfair patterns. This lesson zooms into one major cause. Sampling Bias happens when the way data is collected makes some people or situations more likely to be included than others. The data then misrepresents the real population before any labelling or training happens. The good news is that sampling bias is often the easiest data bias to measure and fix.

![A data collection method that happens to reach one group far more easily than another sampling bias tracing dataset imbalance to this specific collection-level cause the exact collection step responsible for the imbalance identified](../images/sampling-bias/1785973647236-299366528.png)

*This is exactly what sampling bias is: a specific data collection method that reaches some groups far more easily than others causing dataset imbalance.*

---

## 1. Introduction

### 1.1 What is it?

Sampling Bias is a systematic difference between the population a model will serve and the sample of data collected from it. It arises when the chance of being included in the data depends on group membership or on the outcome itself. Common forms are convenience sampling and undercoverage and self-selection and non-response and survivorship and selective labels where outcomes are only seen for cases a past system approved.

### 1.2 Why does it exist?

Representation problems found in a dataset audit always have a cause. Usually the cause is a collection decision such as using only in-app feedback or only English web pages or only approved loans. Naming sampling bias lets teams inspect the collection method itself and change it. Fixing collection is better than repeatedly patching skewed datasets after the fact.

### 1.3 Why should you learn it?

Most AI teams collect data from the channels that are easiest to reach. In India those channels often favour English speakers and smartphone owners and metro users. A model built on such samples will look accurate in testing and then fail for large parts of the real user base. Understanding sampling bias lets you design collection that covers everyone and correct estimates when you cannot.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> In 1936 the Literary Digest magazine mailed about ten million ballots and got over two million replies. It predicted that Alf Landon would beat Franklin Roosevelt in the US presidential election. Roosevelt won in a landslide. The sample came largely from phone directories and car registrations and the magazine's own subscribers who were wealthier than average voters and only a fraction of those contacted replied. A much smaller but better designed poll by George Gallup got the result right. Size did not fix a biased sampling method.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A kisan helpline team in Madhya Pradesh trained a query classifier on messages from its smartphone app. It worked well in testing. After launch on the IVR phone line it misrouted many queries. The app was used mostly by younger farmers near towns who typed in Hinglish. The IVR line served older farmers in villages who spoke Bundeli and Malvi. The data had been sampled from only one channel.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Dataset Bias in the previous lesson describes the skew in the data. Sampling bias analysis is needed to find which collection step caused that skew and to correct for it with better sampling or with weights.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Target population | Everyone the model will serve such as all users of a helpline across all channels |
| Sampling frame | The list or channel data is actually drawn from such as app users only |
| Undercoverage | Parts of the population that the sampling frame cannot reach at all |
| Self-selection bias | People choose whether to take part so the sample over-represents those who opt in |
| Survivorship bias | Only cases that passed some filter remain visible in the data |
| Selective labels | Outcomes are known only for cases a past decision allowed such as repayment only for approved loans |
| Stratified sampling | Sampling a fixed number from each group so that small groups are covered |
| Post-stratification weight | A weight per example equal to population share divided by sample share for its group |

### 3.2 Fundamental principles

The core principle is that every member of the target population should have a known and non-zero chance of being sampled. When the chance differs by group you must either collect differently or correct with weights. When the chance is zero for some group no weighting can help because there is nothing to weight. A bigger sample from a biased frame only gives a more confident wrong answer.

![Dataset Bias covered in the previous lesson being the broader symptom of imbalanced data compared with Sampling Bias being the specific collection method mechanism causing that imbalance](../images/sampling-bias/1785973649193-490826161.png)

*This comparison shows exactly how sampling bias narrows dataset bias down to a specific fixable collection mechanism.*

### 3.3 Important components

- A clear definition of the target population and the groups that matter.
- A record of every collection channel with its expected reach by group.
- A composition check comparing sample shares with population shares.
- A correction plan such as stratified quotas or extra channels or post-stratification weights.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define the target population and list the sampling frames such as app logs and call centre recordings and web forms.
> - Estimate who each frame reaches and who it misses.
> - Compare the collected sample's group shares with the population's shares.
> - Fix coverage gaps by adding channels or quotas for under-reached groups.
> - Where gaps remain compute weights and report the effective sample size so everyone knows how much information is left.

### 4.2 Internal processing

Sampling bias enters before any model sees the data. A collection channel acts like a filter with a different pass rate for each group. The resulting sample has a different group mix and sometimes a different outcome mix than the population. Any metric computed on it such as accuracy or satisfaction is pulled towards the over-sampled groups. A model trained on it fits those groups best.

![A team chooses a specific method for collecting training data that method happening to reach some groups far more easily than others checking if the collection method itself favors reaching one group over another collection reaching every relevant group reasonably evenly if no sampling bias entering the dataset through this specific collection mechanism if yes](../images/sampling-bias/1785973650930-717926327.png)

*This flow is exactly the practical process behind how a collection method itself can introduce bias into a dataset.*

### 4.3 Data flow

Data flows from several channels into a raw pool. Each record should keep its source channel so you can later measure who each channel reached. The pool is checked against population shares and either resampled with quotas or given weights. The balanced or weighted sample then moves to labelling which brings the Annotation Bias risks covered next.

![Why understanding sampling bias matters for fixing collection itself including identifying the exact collection step responsible not just the general imbalance symptom letting a team redesign collection methods to reach every group fairly and narrowing down Dataset Bias covered in the previous lesson to a specific fixable mechanism](../images/sampling-bias/1785973652742-28593040.png)

*Recognizing these benefits together is exactly why identifying the specific collection mechanism matters more than only observing the general imbalance symptom.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A sound collection design uses several complementary channels and tags every record with its channel and group attributes. A composition monitor compares incoming data with the target mix each week. Quotas stop collection from over-filling easy groups. A weighting step corrects the rest before data reaches training or evaluation.

![A specific data collection method getting reviewed for how it actually reaches people collection reach getting compared across every relevant group a method favoring one group getting flagged as a source of sampling bias redesigned collection methods reaching every group more fairly going forward](../images/sampling-bias/1785973654433-154089283.png)

*This end-to-end view is exactly how examining collection reach identifies and fixes sampling bias at its actual mechanism.*

### 5.2 Component interaction

- Dataset Bias in the previous lesson is the symptom and sampling bias is one of its main causes.
- Annotation Bias in the next lesson covers the labelling step that follows collection.
- Evaluation Datasets in Module 1 need the same care because a biased test sample hides failures.
- Fairness Evaluation needs enough examples per group which stratified sampling provides.

### 5.3 Scalability considerations

Stratified quotas and weighting are cheap computations. The real cost is reaching hard groups. A phone survey or field collection in rural areas costs more per example than in-app logging. Plan budgets per group rather than one total sample size.

### 5.4 Where it fits in production

Sampling decisions happen at the start of a data project and whenever a new data source is added. They also matter for evaluation sets and for production monitoring samples that are sent for human review.

---

## 6. Examples

### 6.1 Beginner example

This simulation shows the core effect. In a population of one lakh people some prefer Hindi. A random sample of 2000 gets close to the true share. An in-app survey of 2000 reaches only smartphone owners and badly underestimates Hindi preference even though the sample is the same size.

```python
import numpy as np

rng = np.random.default_rng(1)
n = 100_000
owns_smartphone = rng.random(n) < 0.6
prefers_hindi = np.where(owns_smartphone, rng.random(n) < 0.35, rng.random(n) < 0.75)

random_sample = rng.choice(n, 2000, replace=False)
app_users = np.flatnonzero(owns_smartphone)
app_sample = rng.choice(app_users, 2000, replace=False)

print(f"true share preferring Hindi : {prefers_hindi.mean():.1%}")
print(f"random sample of 2000       : {prefers_hindi[random_sample].mean():.1%}")
print(f"in-app survey of 2000       : {prefers_hindi[app_sample].mean():.1%}")
```

```text
true share preferring Hindi : 50.9%
random sample of 2000       : 52.4%
in-app survey of 2000       : 35.1%
```

### 6.2 Intermediate example

Stratified sampling guarantees enough examples from small groups. With a simple random sample of 600 chats the rural group gets only 27 examples. Sampling 200 per region with pandas gives every group enough data for evaluation.

```python
import pandas as pd

pool = pd.DataFrame({
    "region": ["metro"] * 7000 + ["tier2"] * 2500 + ["rural"] * 500,
    "chat_id": range(10_000),
})

simple = pool.sample(n=600, random_state=0)
stratified = pool.groupby("region", group_keys=False).sample(n=200, random_state=0)

print("simple random sample:", simple.region.value_counts().to_dict())
print("stratified sample   :", stratified.region.value_counts().to_dict())
```

```text
simple random sample: {'metro': 424, 'tier2': 149, 'rural': 27}
stratified sample   : {'metro': 200, 'rural': 200, 'tier2': 200}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Google and the Indian Institute of Science with ARTPARK run Project Vaani which collects speech from people in districts across India. Sampling by district rather than by whoever is easiest to reach online is a deliberate fix for the undercoverage that makes speech systems fail for many Indian languages and dialects.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below shows how to measure and correct sampling bias for a metric. A support team estimates its bot's task success rate from in-app feedback. That channel reaches mostly metro users who have higher success. The code compares sample and population shares and computes post-stratification weights and the effective sample size. It then shows how adding an IVR call channel improves coverage.

```python
import numpy as np
import pandas as pd

rng = np.random.default_rng(3)

population = pd.DataFrame({"region": ["metro", "tier2", "rural"], "share": [0.35, 0.30, 0.35]})
success_rate = {"metro": 0.86, "tier2": 0.74, "rural": 0.58}
reach = {"app_feedback": {"metro": 0.70, "tier2": 0.22, "rural": 0.08},
         "ivr_calls": {"metro": 0.20, "tier2": 0.35, "rural": 0.45}}


def collect(channel, n):
    shares = reach[channel]
    regions = rng.choice(list(shares), n, p=list(shares.values()))
    ok = rng.random(n) < np.vectorize(success_rate.get)(regions)
    return pd.DataFrame({"region": regions, "success": ok.astype(int), "channel": channel})


sample = collect("app_feedback", 3000)
true_rate = sum(success_rate[r] * s for r, s in zip(population.region, population.share))

comp = sample.region.value_counts(normalize=True).rename("sample_share").to_frame()
comp["population_share"] = population.set_index("region").share
comp["weight"] = comp.population_share / comp.sample_share
print("Sample composition from the app feedback channel")
print(comp.round(2).to_string())

sample["w"] = sample.region.map(comp.weight)
naive = sample.success.mean()
weighted = np.average(sample.success, weights=sample.w)
ess = sample.w.sum() ** 2 / (sample.w ** 2).sum()
print(f"\ntrue success rate      : {true_rate:.3f}")
print(f"naive estimate         : {naive:.3f}")
print(f"post-stratified        : {weighted:.3f}")
print(f"effective sample size  : {ess:.0f} of {len(sample)}")

mixed = pd.concat([sample, collect("ivr_calls", 1500)])
print("\nAfter adding 1500 IVR call samples")
print(mixed.region.value_counts(normalize=True).round(2).to_string())
```

```text
Sample composition from the app feedback channel
        sample_share  population_share  weight
region                                        
metro           0.70              0.35    0.50
tier2           0.22              0.30    1.37
rural           0.08              0.35    4.32

true success rate      : 0.726
naive estimate         : 0.811
post-stratified        : 0.727
effective sample size  : 1430 of 3000

After adding 1500 IVR call samples
region
metro    0.53
tier2    0.27
rural    0.20
```

### 7.2 Code explanation

- reach describes who each channel reaches. In practice you estimate it from channel logs and user surveys.
- The naive estimate of 0.811 is far above the true 0.726 because metro users are over-sampled.
- Weights of population share over sample share bring the estimate to 0.727.
- Weighting has a cost. The effective sample size drops from 3000 to about 1430 because a few rural examples carry large weights.
- Adding the IVR channel raises the rural share from 8 to 20 percent which is a better fix than weights alone.

### 7.3 Best coding practices

- Tag every record with its collection channel and keep it through the pipeline.
- Set quotas per group when collecting new data.
- Report effective sample size whenever you use weights.
- Never weight a group that has almost no examples. Collect more instead.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas groupby with sample gives stratified samples in one line.
- scikit-learn train_test_split has a stratify argument to keep group shares in train and test splits.
- statsmodels supports weighted estimates and survey style weights.
- Fairlearn and AIF360 offer reweighing to correct group imbalance before training.

### 8.2 Frameworks

Survey statistics has solved many of these problems already. Techniques such as stratification and post-stratification and raking come from that field. The Python samplics package implements many of them for complex survey designs.

### 8.3 Tools

Crowdsourced data platforms such as Mozilla Common Voice record optional demographic details so users can see who is under-represented. Label Studio and similar tools can add channel and group metadata to every item before labelling.

### 8.4 When to use each

Use stratified sampling when you control collection. Use additional channels when a group is missing from your frame. Use post-stratification weights when collection is done and gaps are moderate. Use selective label methods or controlled exploration when outcomes are seen only for past approvals.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Finds the exact collection step that causes skew.
- Quotas and extra channels fix the cause rather than the symptom.
- Weights can correct metrics quickly when recollection is not possible.
- Stratified evaluation sets make fairness checks reliable for small groups.

### 9.2 Drawbacks

- Reaching under-covered groups costs more per example.
- Weights cannot fix groups the frame never reached.
- Large weights reduce the effective sample size and add noise.
- Population shares themselves may be uncertain or out of date.

### 9.3 Trade-offs

Sampling fixes trade money and time for coverage. Weighting is fast and cheap but loses statistical power. New channels and field collection are slower and costlier but add real information. Most teams weight in the short term while building better channels.

### 9.4 Common mistakes

- Assuming a large sample is representative because of its size.
- Collecting only from the easiest channel such as in-app feedback.
- Training a credit model only on approved applicants and ignoring selective labels.
- Dropping the channel field so the bias can no longer be measured.

---

## 10. Best Practices

### 10.1 Industry standards

Survey and polling practice uses defined frames and stratified samples and published weights. AI teams increasingly borrow this practice by setting per-group quotas for data collection and stratifying evaluation sets by key groups.

### 10.2 Optimization techniques

Combine several channels whose reach complements each other such as app and IVR and field agents. Use stratified evaluation sets so small groups have stable metrics.

### 10.3 Performance recommendations

Review the sampling plan before collection starts. Changing a collection design after a million records costs far more than changing it on paper.

---

## 11. Real Company Usage

### 11.1 Literary Digest poll

The Literary Digest's 1936 poll with over two million replies wrongly predicted the US election. Its frame over-represented wealthier households and only a minority of those contacted replied. It remains the textbook example of sampling bias.

### 11.2 Boston Street Bump app

Boston's Street Bump app used smartphone sensors to detect potholes. Kate Crawford noted in 2013 that it collected more reports from areas with more smartphone owners which skewed toward wealthier neighbourhoods unless corrected.

### 11.3 Project Vaani

Project Vaani by IISc and ARTPARK with Google collects speech from districts across India. It samples by geography to cover languages and dialects that online data misses.

### 11.4 Mozilla Common Voice

Mozilla's Common Voice dataset is crowdsourced and records optional speaker age and gender and accent. Publishing these breakdowns makes its sampling gaps visible to anyone using it.

### 11.5 Twitter as a sample

A 2019 Pew Research Center study found that US Twitter users were younger and more educated than the general public and that a small share of users wrote most tweets. Models trained on such data do not represent the general population.

### 11.6 Selective labels research

Lakkaraju and colleagues described the selective labels problem in 2017 using judicial bail decisions where outcomes are only observed for released defendants. The same issue affects loan default data in lending.

### 11.7 Production architecture

A typical production setup tags all data with channel and group fields and runs a weekly composition report against target shares. Collection jobs have per-group quotas. Evaluation sets are stratified and analytics dashboards show both raw and weighted metrics.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Design and test a sampling plan for a voice assistant that helps users book gas cylinders across Hindi speaking states.

### 12.2 Step-by-step implementation

1. Define the target population with shares by state and urban or rural and age band.
2. List two or three collection channels and estimate each channel's reach by group.
3. Simulate collecting 5000 utterances from your planned channel mix and compare shares with the target.
4. Add quotas or a new channel to close the biggest gap and simulate again.
5. Compute weights for any remaining gap and report the effective sample size.

### 12.3 Production-ready approach

A production-ready version stores the target mix in config and runs a composition monitor on incoming data. It enforces quotas in collection jobs and publishes weighted and unweighted metrics side by side.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is losing the channel field during data cleaning so later analysis cannot tell where records came from. Another is computing weights from out of date population shares.

### 13.2 Debugging techniques

When a model underperforms for one group check how many training examples came from each channel for that group. A group served by a channel with little data collection is the usual cause.

### 13.3 Monitoring

Monitor group shares of incoming data every week and alert when a group falls below its target. Also monitor the effective sample size of weighted metrics.

### 13.4 Logging

Log channel and collection date and group fields for every record. Record the population shares and weights used for each analysis.

### 13.5 Privacy and consent

Reaching new groups often means new collection such as call recordings or field surveys. Each needs clear consent and a stated purpose under the DPDP Act. Keep group attributes separate from content and only as detailed as the analysis needs.

### 13.6 Cost optimization

Spend collection budget where coverage is weakest. A thousand extra rural samples usually improve a model more than ten thousand extra metro samples. Use weights for small residual gaps rather than costly recollection.

---

## 14. Summary

### 14.1 Key takeaways

- Sampling Bias happens when collection gives some groups a higher chance of inclusion.
- Common forms include undercoverage and self-selection and survivorship and selective labels.
- A bigger sample from a biased frame does not fix the bias.
- Fix it with better channels and quotas and correct residual gaps with weights.

### 14.2 Important points to remember

- Tag every record with its collection channel.
- Compare sample shares with the target population before training.
- Report effective sample size when weighting.
- The next lesson covers Annotation Bias which arises when humans label the collected data.

### 14.3 Quick revision

Sampling Bias is the skew created by how data is collected. It makes some groups more likely to be included and pulls metrics and models toward them. Stratified collection and extra channels fix it at the source and post-stratification weights correct what remains. The next lesson covers Annotation Bias which can creep in when humans label the data.

