# What is BigQuery ML and when would you use it instead of a dedicated ML platform

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-bigquery-ml-and-when-would-you-use-it-instead-of-a-dedicated-ml-platform

#### **Interviewer:**

What is BigQuery ML and when would you use it instead of a dedicated ML platform?

#### **Himanshu:**

BigQuery ML lets you train and run machine learning models directly within BigQuery using SQL rather than a separate ML platform.

You would use it when the modeling need is straightforward enough that SQL based model training fits without needing Vertex AI's fuller capability.

#### **Interviewer:**

Why would training a model directly in BigQuery using SQL matter for a team without dedicated machine learning engineering resources?

#### **Himanshu:**

- A team already skilled in SQL can build a working model without learning a separate ML framework or platform
- BigQuery ML keeps the whole workflow within the same environment the team's data already lives in
- That accessibility lowers the barrier for a team wanting to experiment with machine learning without heavy new investment

#### **Interviewer:**

What kind of modeling need would outgrow BigQuery ML's SQL based approach and require a dedicated platform like Vertex AI instead?

#### **Himanshu:**

A complex deep learning model or one needing extensive custom feature engineering beyond what SQL based training reasonably supports.

Vertex AI's fuller capability fits that more demanding need better than BigQuery ML's more constrained SQL based approach.

#### **Interviewer:**

Would you recommend BigQuery ML for every machine learning use case a team encounters regardless of complexity?

#### **Himanshu:**

No its accessibility fits simpler modeling needs well but should not be forced onto a truly complex modeling requirement.

Matching the tool to the model's real complexity avoids either overengineering a simple need or underpowering a complex one.

#### **Interviewer:**

Have you used BigQuery ML for a real modeling need where its SQL based simplicity was the right fit for the team?

#### **Himanshu:**

Yes a team wanted a straightforward churn prediction model without investing in a separate dedicated ML platform or new skill set.

BigQuery ML let that team build and evaluate the model directly within their existing SQL workflow without additional tooling overhead.

That fit worked specifically because the modeling need was simple enough not to require Vertex AI's fuller capability.
