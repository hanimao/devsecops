# Sentinel: a web app protected by AWS WAF

Sentinel is a small demo login portal that runs on AWS behind a web application firewall (WAF). It shows how to protect an app in layers: malicious requests are blocked at the edge, the app runs in a private network, and all the infrastructure is written as code with Terraform.

![Sentinel](/images/demo1.png)

**Status:** work in progress. Finalised for deployment.

**How a request travels**


1. A user visits the site. Route 53 points the domain name at the load balancer.
WAF, which is attached to the load balancer, inspects the request. Bad requests get a 403 Forbidden and never reach the app.
2. The load balancer sends good requests to the app in the private subnets.
3. The app has no public address, so the only way in is through the load balancer, and the firewall checks every request there


Every rule sends metrics to CloudWatch and keeps sample requests, so you can see what was blocked and why.


### Firewall

| Resource | What it does |
| --- | --- |
| Web ACL | Holds the firewall rules listed above |
| Web ACL association | Attaches the firewall to the load balancer |

## How the firewall works

AWS WAF checks every web request before it reaches the app. Bad requests get a `403 Forbidden`, and everything else is allowed through. Rules run in this order:

| Order | Rule | What it blocks |
| --- | --- | --- |
| 0 | Missing User-Agent | Basic bots that don't say what browser they are |
| 1 | Rate limit | Any IP address sending more than 100 requests in 5 minutes |
| 2 | Country block | Requests from different countries |
| 10 | AWS Common Rule Set | Common attacks, such as cross-site scripting (XSS) |
| 11 | AWS Known Bad Inputs | Patterns linked to known exploits |
| 12 | AWS SQL Injection | Database commands hidden in user input |

## Demo

Set the address of the deployed site:

```bash
URL=https://sentinel.hanimao.com
```

![architecture-diagram](/images/demo.svg)

