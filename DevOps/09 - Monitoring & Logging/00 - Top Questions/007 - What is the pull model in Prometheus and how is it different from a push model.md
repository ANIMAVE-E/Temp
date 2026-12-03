# What is the pull model in Prometheus and how is it different from a push model

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-pull-model-in-prometheus-and-how-is-it-different-from-a-push-model

#### **Interviewer:**

What is the pull model in Prometheus and how is it different from a push model?

#### **Himanshu:**

The pull model means Prometheus itself actively scrapes metrics from targets on a defined interval.

A push model instead has each target actively sending its metrics to a central collector rather than being scraped.

#### **Interviewer:**

Why would Prometheus's pull model be preferred over a push model in many setups?

#### **Himanshu:**

- Pulling gives Prometheus direct control over exactly when and how often scraping happens
- It makes it easy to see a target is down if a scrape simply fails
- A push model can silently miss detecting a dead sender since nothing signals it stopped pushing

#### **Interviewer:**

What scenario would favor a push model over Prometheus's default pull approach?

#### **Himanshu:**

A short lived batch job that finishes before Prometheus would ever get a chance to scrape it.

For that case pushing metrics to an intermediate gateway before the job exits makes more sense.

#### **Interviewer:**

Would you mix both pull and push patterns within the same monitoring setup?

#### **Himanshu:**

Yes using pull as the default with a push gateway specifically for short lived jobs is a common practical combination.

That mix covers both long running services and ephemeral jobs without forcing either into the wrong actual pattern.

#### **Interviewer:**

Have you run into a real scenario where the pull model's target down detection mattered?

#### **Himanshu:**

Yes a service crashed and Prometheus immediately flagged the scrape target as down triggering an alert.

With a push model that same crash could have gone unnoticed until someone noticed missing data manually.

That incident reinforced why the pull model's built in target health signal mattered for our specific setup.
