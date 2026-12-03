# How would you communicate reliability tradeoffs to non technical stakeholders

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-communicate-reliability-tradeoffs-to-non-technical-stakeholders

#### **Interviewer:**

How would you communicate reliability tradeoffs to non technical stakeholders?

#### **Himanshu:**

Frame the tradeoff in business terms like cost risk and customer impact rather than technical jargon.

Concrete numbers such as expected downtime cost or customer churn risk land far better than abstract technical explanations.

#### **Interviewer:**

Why does translating a technical tradeoff into business terms matter so much for getting stakeholder buy in?

#### **Himanshu:**

- Non technical stakeholders make decisions based on business impact not technical detail
- A clear business framing lets them weigh the tradeoff against their own priorities directly
- Without that translation the conversation stalls on jargon nobody outside engineering understands

#### **Interviewer:**

Could you give an example of translating a specific technical reliability tradeoff into business language?

#### **Himanshu:**

Instead of discussing database replication lag frame it as the risk of losing a few minutes of customer orders.

That framing makes the abstract technical risk concrete and immediately understandable to a non technical audience.

#### **Interviewer:**

What would you do if a stakeholder pushed back on a reliability investment after hearing the business framing?

#### **Himanshu:**

Dig into their specific concern and provide more concrete data rather than repeating the same argument louder.

Sometimes pushback reveals a valid point worth incorporating rather than simply an obstacle to overcome.

#### **Interviewer:**

Have you successfully used business framing to win support for a reliability investment that was initially resisted?

#### **Himanshu:**

Yes translating replication lag risk into potential lost revenue per minute finally got budget approved for a fix.

The same request framed in purely technical terms had been rejected twice before that reframing changed the outcome.

It taught me how much the framing itself matters just as much as the underlying technical argument being made.
