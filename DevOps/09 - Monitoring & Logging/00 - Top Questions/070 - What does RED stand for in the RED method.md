# What does RED stand for in the RED method

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-does-red-stand-for-in-the-red-method

#### **Interviewer:**

What does RED stand for in the RED method?

#### **Himanshu:**

Rate tracks how many requests a service handles per unit time.

Errors tracks the rate of failed requests and duration tracks how long requests take to complete.

#### **Interviewer:**

Why do these three specifically capture what matters for a request driven service?

#### **Himanshu:**

- Rate gives context for how much load the service is currently under
- Errors gives the clearest signal that something is broken
- Duration gives the clearest signal of degraded performance short of outright failure

#### **Interviewer:**

Would you consider RED sufficient on its own for a request driven service?

#### **Himanshu:**

It covers request health well but says nothing about the underlying resources serving those requests.

Pairing RED with something like USE for the underlying infrastructure gives a fuller picture.

#### **Interviewer:**

How would you decide which of the three RED metrics to alert on most aggressively?

#### **Himanshu:**

Errors typically deserve the tightest alerting since they most directly signal broken functionality.

Duration often gets a slightly looser threshold since brief latency blips are more common and less severe.

#### **Interviewer:**

Have you built dashboards specifically structured around RED for a real service?

#### **Himanshu:**

Yes we built a standard RED dashboard template every service on our platform used consistently.

That consistency let anyone check a service's request health at a glance regardless of who owned it.

It became the default first check whenever someone reported a service feeling slow or unreliable.
