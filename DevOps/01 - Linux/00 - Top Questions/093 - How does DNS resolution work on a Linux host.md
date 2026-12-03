# How does DNS resolution work on a Linux host

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-does-dns-resolution-work-on-a-linux-host

#### **Interviewer:**

How does DNS resolution work on a Linux host?

#### **Himanshu:**

An application asks for a hostname to be resolved into an IP address.

The resolver checks local files first and specifically etc hosts and before going anywhere else.

If nothing matches there and it falls back to whatever nameserver is configured in etc resolv.conf.

#### **Interviewer:**

What happens after it reaches that configured nameserver?

#### **Himanshu:**

That nameserver either already has the answer cached from a previous lookup or it goes and asks around on your behalf until it finds the actual answer.

The result then gets returned back down the chain and all the way to the original application that made the request.

#### **Interviewer:**

Why would you specifically check etc hosts when debugging a DNS related issue?

#### **Himanshu:**

Because a stale or incorrect entry there completely overrides real DNS resolution and it is easy to forget it even exists during debugging.

I have seen someone spend an hour debugging what looked like a DNS propagation issue and before realizing etc hosts had a hardcoded and outdated IP address that was silently taking priority the entire time.

#### **Interviewer:**

How would you test DNS resolution directly and bypassing the application entirely?

#### **Himanshu:**

Dig hostname or nslookup hostname.

Both query DNS directly and show you exactly what came back from the actual DNS system and completely separate from whatever the application itself might be doing internally.

#### **Interviewer:**

On a modern desktop or server and is resolv.conf still the whole story or has that changed?

#### **Himanshu:**

It has changed somewhat.

A lot of modern systems run systemd-resolved. This manages resolv.conf automatically and sometimes even pointing it at a local stub resolver rather than directly at an external nameserver.

Understanding that extra layer matters when debugging DNS on a newer system. Since editing resolv.conf directly might not have the effect you expect if something else is actively managing it.
