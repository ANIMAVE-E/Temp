# What is an Elastic Pool in Azure SQL and when would you use one

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-an-elastic-pool-in-azure-sql-and-when-would-you-use-one

#### **Interviewer:**

What is an Elastic Pool in Azure SQL and when would you use one?

#### **Himanshu:**

An Elastic Pool shares a set amount of compute resources across multiple databases that individually have variable and unpredictable usage.

You would use one when running many databases whose peak usage times do not all overlap letting them efficiently share pooled capacity.

#### **Interviewer:**

Why does resource sharing across many databases make sense specifically when their peak usage times do not overlap?

#### **Himanshu:**

- Provisioning each database individually for its own peak wastes capacity during that database's quiet periods
- Pooled resources let one database's quiet period effectively subsidize another database's peak demand
- That sharing reduces overall cost compared to provisioning every database for its own worst case scenario independently

#### **Interviewer:**

What kind of scenario would be a poor fit for an Elastic Pool despite having multiple databases involved?

#### **Himanshu:**

Many databases that all tend to peak simultaneously would not benefit from pooling since there is little quiet capacity to share.

An Elastic Pool's value depends specifically on usage patterns being staggered rather than synchronized across the pooled databases.

#### **Interviewer:**

How would you determine whether a set of databases is a good candidate for an Elastic Pool rather than individual provisioning?

#### **Himanshu:**

Review each database's real usage pattern over time to confirm their peaks truly do not overlap significantly with each other.

That data driven analysis avoids assuming pooling will help without confirming the usage patterns truly support that assumption.

#### **Interviewer:**

Have you used an Elastic Pool to reduce cost across a set of databases with staggered usage patterns?

#### **Himanshu:**

Yes a multi tenant application had dozens of small databases each individually provisioned for their own worst case peak usage.

Consolidating them into an Elastic Pool cut overall cost significantly since their actual peaks rarely aligned across the whole set.

That change reflected a real understanding of the usage pattern rather than a blind assumption that pooling would automatically help.
