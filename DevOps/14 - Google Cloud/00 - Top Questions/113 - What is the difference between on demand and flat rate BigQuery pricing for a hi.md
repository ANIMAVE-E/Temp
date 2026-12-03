# What is the difference between on demand and flat rate BigQuery pricing for a high volume workload

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-on-demand-and-flat-rate-bigquery-pricing-for-a-high-volume-workload

#### **Interviewer:**

What is the difference between on demand and flat rate BigQuery pricing for a high volume workload?

#### **Himanshu:**

On demand pricing charges per byte scanned which can accumulate significant cost at high query volume.

Flat rate pricing charges a fixed cost for reserved slot capacity which often becomes more economical once volume crosses a certain threshold.

#### **Interviewer:**

Why would a high volume workload specifically benefit more from flat rate pricing than on demand pricing's per byte scanned model?

#### **Himanshu:**

- On demand cost scales directly with data scanned which grows proportionally with high query volume
- Flat rate cost stays fixed regardless of how much of that reserved capacity gets used
- At high enough volume the fixed flat rate cost becomes lower than the accumulated on demand cost would be

#### **Interviewer:**

What analysis would you do before deciding whether a high volume workload should move from on demand to flat rate pricing?

#### **Himanshu:**

Compare the workload's actual historical on demand spend against the equivalent cost of a slot reservation sized for that same volume.

That direct comparison grounds the decision in real cost data rather than a general assumption about which pricing model is cheaper.

#### **Interviewer:**

Would you switch every high volume workload to flat rate pricing without first confirming the cost comparison favors that switch?

#### **Himanshu:**

No switching without confirming the comparison risks committing to a fixed cost that ends up higher than the actual on demand spend.

Grounding the decision in real usage data avoids that risk of committing to a worse deal than the current pricing model.

#### **Interviewer:**

Have you compared on demand and flat rate pricing for a real high volume BigQuery workload before making a switch?

#### **Himanshu:**

Yes a workload's on demand spend had grown substantially and a direct comparison showed flat rate pricing would clearly cost less.

That comparison confirmed the switch was financially justified rather than assuming flat rate was automatically the better option.

The resulting switch delivered the predicted savings once implemented based on that grounded cost analysis.
