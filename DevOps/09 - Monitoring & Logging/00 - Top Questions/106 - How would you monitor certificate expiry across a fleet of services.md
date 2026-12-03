# How would you monitor certificate expiry across a fleet of services

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-monitor-certificate-expiry-across-a-fleet-of-services

#### **Interviewer:**

How would you monitor certificate expiry across a fleet of services?

#### **Himanshu:**

Running a scheduled check connecting to each service and reading the expiry date from its presented certificate.

Alerting well ahead of expiry rather than waiting until the certificate is about to lapse entirely.

#### **Interviewer:**

Why would you check the live presented certificate rather than tracking expiry dates in a separate inventory?

#### **Himanshu:**

- A live check reflects exactly what a real client would see connecting right now
- A separate inventory can drift out of sync if a certificate gets renewed without updating the record
- Checking live avoids trusting a record that might already be stale

#### **Interviewer:**

How much lead time would you want before an expiry alert to give enough room to renew it comfortably?

#### **Himanshu:**

Enough time to handle a renewal process that hits an unexpected delay often meaning a few weeks rather than days.

A short warning window leaves no room to recover if the renewal process itself runs into a snag.

#### **Interviewer:**

Would you automate certificate renewal entirely or keep monitoring as a manual safety net alongside automation?

#### **Himanshu:**

Automating renewal where possible while still keeping expiry monitoring as an independent safety net.

That safety net catches a case where automated renewal itself silently failed for some unexpected reason.

#### **Interviewer:**

Have you caught a real certificate about to expire through this kind of monitoring before it caused an outage?

#### **Himanshu:**

Yes a scheduled check caught a certificate approaching expiry that automated renewal had silently failed to renew.

We manually renewed it with time to spare well before it would have caused a real outage.

That catch reinforced why monitoring expiry independently mattered even with automated renewal already in place.
