# Data Analyst

*role roadmap* · about 380 hours · Machine Learning, Databases, Absolute Beginners

> Step by step guide to becoming a data analyst in 2026

Source: https://roadmap.algorithmxlr8.io/data-analyst

A data analyst turns raw numbers into answers people can act on. You pull data from databases and files, clean it, explore it, and present clear findings through charts, dashboards and short written summaries.
The job is as much about asking good questions and explaining results as it is about tools. SQL, a spreadsheet, a bit of Python and a BI tool will carry you a long way.

## 1. Data Fundamentals

### Overview

Start by understanding what data is and how analysts talk about it. These ideas show up in every project.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-collection-understanding/structured-data

- *article*: [Data analysis](https://en.wikipedia.org/wiki/Data_analysis)

### Types of data

Numeric, categorical, ordinal, text and time based data each need different handling. Knowing the type tells you which chart or test fits.

### Structured vs unstructured

Tables with rows and columns are structured. Free text, images and logs are not and need extra work first.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-collection-understanding/unstructured-data

### The analysis process

Ask a question, collect data, clean, explore, analyse, communicate and follow up. Real projects loop through these steps many times.

### Data sources

Databases, spreadsheets, APIs, web analytics and surveys. Learn who owns each source and how fresh it is.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-collection-understanding/data-sources

### Data ethics and privacy

Handle personal data carefully, follow rules like GDPR and avoid analysis that harms people.

- *article*: [General Data Protection Regulation](https://en.wikipedia.org/wiki/General_Data_Protection_Regulation)

## 2. Spreadsheets

### Overview *(rec)*

Spreadsheets are where many analysts start and many businesses live. Mastering them makes you fast at small tasks.

- *official*: [Excel help and learning](https://support.microsoft.com/en-us/excel)
- *official*: [Google Sheets help](https://support.google.com/docs/topic/9054603)

### Formulas and functions

SUM, IF, COUNTIFS, XLOOKUP and text functions cover most daily needs.

### Pivot tables

Summarise thousands of rows in seconds by dragging fields. A core analyst skill.

Lesson: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/module-3-data-manipulation/pivot-table

### Charts in sheets

Build clear bar, line and scatter charts quickly for early exploration.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-3-matplotlib/bar-chart

### Macros and scripts *(opt)*

Automate repetitive work with recorded macros or Apps Script.

### Data cleaning in sheets

Remove duplicates, fix types, split columns and use find and replace safely.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-1-data-cleaning/introduction-to-data-cleaning

### Power Query

Repeatable import and transform steps inside Excel. Great for monthly reports.

## 3. SQL

### Overview *(rec)*

SQL is the most important tool for an analyst. Most business data sits in relational databases and SQL is how you get it out.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-select

- *course*: [SQLBolt interactive lessons](https://sqlbolt.com/)
- *official*: [PostgreSQL documentation](https://www.postgresql.org/docs/)

### SELECT and filtering

Choose columns, filter with WHERE, sort, limit and handle nulls correctly.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-where

### Aggregation and GROUP BY

Count, sum and average by group, and filter groups with HAVING.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-group-by

### Joins

Combine tables with inner, left and full joins. Understand how a bad join silently duplicates rows.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/inner-join

### Subqueries and CTEs

Break big questions into readable steps with WITH clauses.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/ctes

### Window functions

Rank rows, compute running totals and compare to the previous row without collapsing data.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/window-functions

### Date and string functions

Truncate dates, compute periods and clean text directly in queries.

### Query performance basics

Read an execution plan, understand indexes and avoid scanning huge tables needlessly.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/query-optimization-basics

### Data modelling concepts

Fact and dimension tables, star schemas and keys help you navigate a warehouse.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/schema-design-basics

### More

#### checkpoint

Checkpoint: Data access. You can answer a business question by writing a SQL query and summarising the result in a spreadsheet.

## 4. Statistics

### Overview *(rec)*

Statistics keeps you from fooling yourself. It tells you what a pattern really means and how sure you can be.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/statistics/mean

- *article*: [Statistics](https://en.wikipedia.org/wiki/Statistics)
- *course*: [Khan Academy: Statistics and probability](https://www.khanacademy.org/math/statistics-probability)

### Descriptive statistics

Mean, median, mode, variance and percentiles describe the shape of data. Median often beats mean for skewed data.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/exploratory-data-analysis-eda/statistical-summary

### Probability basics

Events, conditional probability and common distributions underpin every test.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/probability/conditional-probability

### Distributions

Normal, binomial and long tailed shapes. Spot which one your data resembles before choosing a method.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/ann-search-mathematics/probability-distributions

### Sampling and bias

Learn how samples are drawn and where bias creeps in. A big biased sample is still biased.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/statistics/sampling

### Hypothesis testing

P values, confidence intervals, t tests and chi squared tests. Learn what they do and do not prove.

Lesson: https://algorithmxlr8.io/ai/engineering/home/math-statistics/statistics/hypothesis-testing

### Correlation vs causation

Two things moving together does not mean one causes the other. Think about confounders.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/exploratory-data-analysis-eda/correlation-analysis

### A/B testing

Design experiments, calculate sample size and read results without peeking early.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/production-machine-learning/a-b-testing

- *article*: [A/B testing](https://en.wikipedia.org/wiki/A/B_testing)

## 5. Python for Analysis

### Overview *(rec)*

Python handles larger data and repeatable analysis that spreadsheets struggle with.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-what-is-python

- *official*: [Python documentation](https://docs.python.org/3/)

### Python basics

Variables, loops, functions, lists and dictionaries. A few weeks of practice is enough to start.

Lesson: https://algorithmxlr8.io/languages/python/module-1-introduction-to-python/python-what-is-python

### Jupyter notebooks

Mix code, output and notes in one document. The standard place to explore data.

- *official*: [Project Jupyter](https://jupyter.org/)

### pandas

The main library for tables in Python: load, filter, group, merge and reshape.

Lesson: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/module-2-pandas-fundamentals/introduction-to-pandas

- *official*: [pandas documentation](https://pandas.pydata.org/docs/)

### NumPy

Fast arrays and math that pandas is built on.

Lesson: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/module-1-numpy-fundamentals/introduction-to-numpy

- *official*: [NumPy documentation](https://numpy.org/doc/)

### Polars *(alt)*

A newer, very fast dataframe library that is great for larger files.

### R and tidyverse *(alt)*

A strong alternative focused on statistics and clean data workflows.

- *official*: [Tidyverse](https://www.tidyverse.org/)

## 6. Data Cleaning

### Overview *(rec)*

Most of an analyst's time goes here. Dirty data gives confident but wrong answers.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-1-data-cleaning/introduction-to-data-cleaning

### Missing values

Decide whether to drop, fill or flag. Always ask why values are missing.

Lesson: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/module-2-pandas-fundamentals/handling-missing-values

### Duplicates and keys

Find repeated records and make sure each row means what you think it means.

Lesson: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/module-2-pandas-fundamentals/removing-duplicates

### Fixing types and formats

Dates, currencies, units and text casing cause many silent errors.

Lesson: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/module-2-pandas-fundamentals/changing-data-types

### Outliers

Investigate extreme values. They may be errors or the most interesting rows.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/exploratory-data-analysis-eda/outlier-detection

### Validation checks

Add simple tests for ranges, totals and row counts so problems show up early.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-1-data-cleaning/data-validation

### Documenting changes

Keep a log of every cleaning step so someone else can repeat your work.

## 7. Exploratory Analysis

### Overview *(rec)*

Before testing anything, look at the data from many angles. Exploration finds the questions worth answering.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/exploratory-data-analysis-eda/univariate-analysis

### Summary statistics

Check counts, ranges and group level numbers first.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/exploratory-data-analysis-eda/statistical-summary

### Distributions and plots

Histograms, box plots and scatter plots reveal shape and relationships.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-3-matplotlib/histogram

### Segmentation

Break results down by customer type, region or channel. Averages often hide the story.

### Time series basics

Trends, seasonality and moving averages for data over time.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-collection-understanding/time-series-data

### Feature relationships

Correlation matrices and cross tabs show which fields move together.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/exploratory-data-analysis-eda/feature-relationships

### Asking follow up questions

Every finding should trigger why, so what and what next.

## 8. Data Visualization

### Overview *(rec)*

A good chart makes the point in seconds. A bad one hides it or misleads.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-2-visualization-fundamentals/why-data-visualization

- *article*: [Edward Tufte on data visualization](https://en.wikipedia.org/wiki/Edward_Tufte)

### Choosing the right chart

Line for trends, bar for comparison, scatter for relationships, and rarely pie.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-2-visualization-fundamentals/choosing-the-right-chart

### Design principles

Reduce clutter, use color with purpose, label directly and start bar axes at zero.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-2-visualization-fundamentals/visualization-best-practices

### matplotlib and seaborn

Standard Python plotting libraries for quick and publication quality charts.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-3-matplotlib/line-plot

- *official*: [matplotlib documentation](https://matplotlib.org/stable/)

### Interactive charts

Plotly and Altair add hover and filters for exploration.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-5-plotly/interactive-charts

### Accessibility in charts

Use colorblind safe palettes and do not rely on color alone.

### Avoiding misleading charts

Truncated axes, cherry picked ranges and dual axes can distort the truth.

## 9. BI Tools and Dashboards

### Overview *(rec)*

Dashboards let stakeholders explore numbers without asking you each time.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-5-plotly/interactive-dashboards

### Power BI *(rec)*

Microsoft's BI tool with strong Excel integration and the DAX language.

- *official*: [Power BI documentation](https://learn.microsoft.com/en-us/power-bi/)

### Tableau *(alt)*

A leading visual analytics tool known for flexible and beautiful charts.

### Looker Studio *(alt)*

Free Google tool for fast dashboards on Google data.

### Metabase *(alt)*

Open source BI that lets teams ask questions with little SQL.

- *opensource*: [Metabase](https://github.com/metabase/metabase)

### Dashboard design

Lead with the key metrics, group related views and keep filters simple.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-5-plotly/interactive-dashboards

### Semantic layers and metrics

Define a metric once so every report agrees on revenue or active users.

### Refresh and performance

Schedule updates and use extracts or aggregates so dashboards load fast.

### More

#### checkpoint

Checkpoint: Analyst toolkit. You can clean a messy dataset, explore it in Python and publish a dashboard that answers a stakeholder question.

## 10. Business Metrics

### Overview *(rec)*

Numbers mean little without business context. Learn how companies measure success.

### KPIs and OKRs

Pick a few metrics that tie to goals. Distinguish leading from lagging indicators.

### Funnels and conversion

Track users across steps and find where they drop off.

### Retention and cohorts

Group users by start date and see how behavior changes over time.

### Revenue and unit economics

Understand ARPU, CAC, LTV and margin.

### Product and marketing analytics

Events, attribution, campaigns and web analytics tools.

- *official*: [Google Analytics help](https://support.google.com/analytics)

### Finance and operations metrics

Budget versus actual, inventory turns and cycle times.

## 11. Data Storytelling

### Overview *(rec)*

Findings only matter when people act on them. Communication is a core analyst skill.

Lesson: https://algorithmxlr8.io/ai/engineering/home/data-visualization/module-2-visualization-fundamentals/data-storytelling

### Know your audience

Executives want the answer and the action. Peers want the method.

### Structuring a narrative

Start with the conclusion, support it with two or three points and end with a recommendation.

### Writing summaries

Short, plain written updates beat long slide decks.

### Presenting results

Rehearse, anticipate questions and be honest about uncertainty.

### Stakeholder management

Clarify the question early, set expectations and agree on definitions.

## 12. Data Warehousing Basics

### Overview *(rec)*

Understanding where analytics data comes from makes you faster and more trusted.

Lesson: https://algorithmxlr8.io/hld/topic/data-warehousing

- *article*: [Data warehouse](https://en.wikipedia.org/wiki/Data_warehouse)

### ETL and ELT

Data is extracted from sources, loaded and transformed. Know which stage a bug lives in.

Lesson: https://algorithmxlr8.io/hld/topic/etl-pipelines

### Cloud warehouses

BigQuery, Snowflake, Redshift and similar systems run SQL over very large data.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-redshift

- *official*: [Google BigQuery documentation](https://cloud.google.com/bigquery/docs)

### dbt basics

SQL based transformation with tests and documentation. Increasingly part of analyst work.

- *official*: [dbt documentation](https://docs.getdbt.com/)

### Data quality and lineage

Know where a number comes from and who to ask when it looks wrong.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/data-collection-understanding/data-quality

## 13. Advanced Analytics

### Overview *(opt)*

Extra methods you can add once the core is solid. Many analyst roles lean toward these over time.

### Intro to machine learning

Regression, classification and clustering with scikit learn for prediction and grouping.

Lesson: https://algorithmxlr8.io/ai/engineering/home/classical-ml/introduction-to-machine-learning/what-is-machine-learning

- *official*: [scikit-learn documentation](https://scikit-learn.org/stable/)

### Forecasting

Predict future values with trend and seasonal models.

### Causal inference basics

Methods such as difference in differences when you cannot run an experiment.

### Text analysis

Count, classify and summarise text feedback.

### AI assisted analysis

Use assistants to draft queries and code, and always verify the output against the data.

## 14. Career and Portfolio

### Overview *(rec)*

Show your skills in a way that hiring managers can quickly trust.

### Portfolio projects

Choose business style questions, share the notebook and a short write up.

### Resume and LinkedIn

Lead with impact: what you analysed and what changed because of it.

### GitHub for analysts

Version your queries and notebooks and write clear readmes.

- *official*: [GitHub Docs](https://docs.github.com/)

### Interview preparation

Practice SQL problems, statistics questions and a case study walkthrough.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/sql-aggregation-interview

### Staying current

Follow a few blogs and communities and keep learning small new tools.

### More

#### checkpoint

Checkpoint: Job ready. You can take an open ended question from raw data to a recommendation and explain your steps and limits.

## FAQ

**Do I need strong math to become a data analyst?**

You need comfortable school level math plus basic statistics: averages, spreads, distributions, correlation and hypothesis tests. You do not need advanced calculus. Clear thinking about what a number means matters more than formulas.

**Should I learn Python or R?**

Pick one. Python has more jobs overall and doubles as a general language, so it is the safer choice. R is excellent for statistics and is common in research and healthcare. SQL is the first thing to learn either way.

**How do I get hired without experience?**

Build three or four portfolio projects on real, messy datasets and write up what you found and what a business should do about it. Show your SQL, your cleaning steps and a dashboard. Public datasets and your own interests are fine sources.

**Will AI tools replace data analysts?**

AI assistants write queries and charts faster, but they cannot know your business context or catch subtle data problems for you. Analysts who verify results, ask better questions and communicate well become more productive, not less needed.

## Related roadmaps

- [sql](sql.md)
- [python](python.md)
- [ai-data-scientist](ai-data-scientist.md)
- [data-engineer](data-engineer.md)

