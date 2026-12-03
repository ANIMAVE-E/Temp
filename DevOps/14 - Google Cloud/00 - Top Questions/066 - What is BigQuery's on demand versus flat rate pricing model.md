# What is BigQuery's on demand versus flat rate pricing model

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-bigquerys-on-demand-versus-flat-rate-pricing-model

#### **Interviewer:**

What is BigQuery's on demand versus flat rate pricing model?

#### **Himanshu:**

On demand pricing charges based on the amount of data scanned by each individual query.

Flat rate pricing charges a fixed cost for a reserved amount of query processing capacity regardless of how much data any individual query scans.

#### **Interviewer:**

Why would an organization with heavy consistent query volume prefer flat rate pricing over the simpler on demand model?

#### **Himanshu:**

- High volume consistent usage under on demand pricing can accumulate significant unpredictable cost over time
- Flat rate pricing gives predictable fixed cost regardless of how much querying happens within that capacity
- That predictability matters significantly for organizations wanting to budget query costs with more certainty

#### **Interviewer:**

What kind of organization would be a poor fit for flat rate pricing given its fixed cost commitment?

#### **Himanshu:**

An organization with light or unpredictable query volume gets little value from committing to flat rate's fixed reserved capacity.

On demand pricing naturally scales with actual usage which suits that kind of lighter or more variable querying pattern better.

#### **Interviewer:**

Would you recommend starting a new BigQuery workload on on demand or flat rate pricing by default?

#### **Himanshu:**

Start on demand by default and move to flat rate only once real usage data shows it would truly reduce cost.

That progression avoids committing to flat rate pricing before understanding whether the organization's real query volume justifies it.

#### **Interviewer:**

Have you switched an organization from on demand to flat rate pricing after real usage data justified that change?

#### **Himanshu:**

Yes an organization's on demand BigQuery costs had grown substantially as query volume increased across many teams over time.

Switching to flat rate pricing based on that real usage data significantly reduced their overall cost while also making it more predictable.

That switch was driven entirely by real measured usage rather than a guess about which pricing model would be more economical.
