# What is the difference between indexing full log content and indexing only labels

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-indexing-full-log-content-and-indexing-only-labels

#### **Interviewer:**

What is the difference between indexing full log content and indexing only labels?

#### **Himanshu:**

Full content indexing lets you search any word inside a log line at the cost of much higher storage.

Label only indexing stores the raw log text unindexed and relies on labels to narrow the search space first.

#### **Interviewer:**

Why would a team accept losing full text search speed in exchange for lower storage cost?

#### **Himanshu:**

- Most log searches during an investigation already start from a known service or severity label
- Scanning within a narrowed label filtered set is fast enough for that common case
- The storage savings compound significantly at high log volume

#### **Interviewer:**

What kind of search would suffer most under a label only approach?

#### **Himanshu:**

Searching for an arbitrary string with no known label to narrow the search first would be slow.

That is the tradeoff. Full text systems handle that case well while label only systems do not.

#### **Interviewer:**

Would you design your log labels differently knowing search relies on them so heavily?

#### **Himanshu:**

Yes. Choosing labels that reflect how people search like service name and severity matters a lot.

A poorly chosen label set makes even a label indexed system frustrating to search through.

#### **Interviewer:**

Have you designed a labeling scheme for a label based log system and did it hold up under real use?

#### **Himanshu:**

Yes we designed labels around service name environment and severity for our Loki deployment.

That scheme covered the overwhelming majority of real investigations without ever needing full text search.

The rare case that needed broader search we handled by temporarily widening the label filter and scanning more.
