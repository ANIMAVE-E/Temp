# What is a package manager and why is it useful

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-a-package-manager-and-why-is-it-useful

#### **Interviewer:**

Why do we even need a package manager?

#### **Himanshu:**

It handles installing software along with all of its dependencies automatically.

It also tracks exactly what is installed. So you can update or remove things cleanly later.

#### **Interviewer:**

What would happen without one?

#### **Himanshu:**

You would be manually downloading and compiling everything yourself.

You would also be manually figuring out what each piece of software depends on and installing those dependencies in the right order.

That gets completely unmanageable fast and especially once you are dealing with more than a handful of servers.

#### **Interviewer:**

Do package managers handle version conflicts well?

#### **Himanshu:**

Mostly and yes and that is one of their core jobs.

Resolving which combination of dependency versions satisfies everything currently installed on the system.

It is not perfect and dependency conflicts still happen sometimes and especially with third party repositories mixed in.

But it is far better than doing all of that resolution by hand.

#### **Interviewer:**

How would you keep a whole fleet of servers consistently updated using a package manager?

#### **Himanshu:**

Manually running updates on each box individually does not scale well past a small number of servers.

In practice this gets automated and either through configuration management tooling or through a controlled patching pipeline that rolls updates out gradually across the fleet.

The goal is consistency and every server ending up with the same package versions and not each one drifting independently over time based on when someone happened to run an update manually.
