# What is Azure Stream Analytics and when would you use it over Data Factory

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-stream-analytics-and-when-would-you-use-it-over-data-factory

#### **Interviewer:**

What is Azure Stream Analytics and when would you use it over Data Factory?

#### **Himanshu:**

Stream Analytics processes real time streaming data using SQL like queries for continuous analysis rather than batch processing.

You would use it over Data Factory when the need is truly real time analysis rather than scheduled batch data movement.

#### **Interviewer:**

Why does this real time versus batch distinction matter so much for choosing between these two services?

#### **Himanshu:**

- Data Factory is fundamentally designed around scheduled or triggered batch data movement patterns
- Stream Analytics is designed around continuous processing of data as it arrives in real time
- Using the wrong tool for the wrong pattern either adds unnecessary latency or unnecessary complexity

#### **Interviewer:**

What kind of real time use case would specifically require Stream Analytics rather than a batch oriented approach through Data Factory?

#### **Himanshu:**

Detecting an anomaly in sensor data within seconds of it occurring requires Stream Analytics's continuous real time processing model.

A batch approach through Data Factory would introduce delay incompatible with that kind of time sensitive detection requirement.

#### **Interviewer:**

Would you ever use both Stream Analytics and Data Factory together within the same overall data platform?

#### **Himanshu:**

Yes a common pattern uses Stream Analytics for real time processing while Data Factory handles separate scheduled batch integration needs.

That combination lets each service handle the part of the data platform it was specifically designed to handle best.

#### **Interviewer:**

Have you chosen between Stream Analytics and Data Factory for a real workload based on its actual latency requirements?

#### **Himanshu:**

Yes a fraud detection use case needing near instant analysis clearly required Stream Analytics rather than any batch oriented approach.

A separate nightly reporting pipeline on the same platform used Data Factory since batch processing was perfectly sufficient for that need.

Both choices reflected matching the tool to the real latency requirement rather than defaulting to one option for every data need.
