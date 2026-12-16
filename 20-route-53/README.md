# Amazon Route 53 (DNS)  
**🔴 Paid (theory only)**

> **In one line:** AWS's DNS service. It turns names like example.com into IP addresses and can route users smartly.

## What is it?
Route 53 is AWS's DNS service. It translates names like `example.com` into IP addresses and can route users based on health, latency or location.

## Why does it exist?
Humans remember names, computers use IPs. DNS translates between them. Route 53 is a reliable, scalable DNS that also supports health checks and routing policies (latency, failover, geo) and private DNS inside VPCs.

## When should you use it?
- Hosting DNS for a public domain.
- Pointing a domain to a load balancer, CloudFront or S3 website.
- Private DNS names inside VPCs.
- Multi-region routing and failover.

## When should you NOT use it?
- You already use another DNS provider that meets your needs (although Route 53 integrates best with AWS).

## Key benefits
- Highly available and fast.
- Alias records to AWS resources (free queries for alias to many AWS resources).
- Health checks and failover.
- Private hosted zones for internal names.

## Key concepts
| Term | Meaning |
|---|---|
| **Hosted zone** | A container for the DNS records of a domain. Public or private. |
| **A / AAAA record** | Maps a name to an IPv4 / IPv6 address. |
| **CNAME** | Maps a name to another name (not allowed at the domain apex). |
| **Alias record** | Route 53-specific record pointing to AWS resources, works at the apex. |
| **TTL** | How long resolvers cache the answer. |
| **Routing policies** | Simple, weighted, latency, failover, geolocation, geoproximity, multi-value. |

## Real-world example
Every public website domain, plus private DNS names inside VPCs.

**Scenario:** `www.example.com` points through an Alias record to an ALB. A failover policy sends users to a backup site in another region if the health check on the primary fails.

## Diagram
```mermaid
flowchart LR
  U["User types example.com"] --> R["Route 53 Hosted Zone"] --> A["A record / Alias"] --> LB["Load Balancer or CloudFront"]
```

## How it works
1. Create a hosted zone for your domain.
2. Point your registrar's name servers to Route 53.
3. Add records (A, AAAA, CNAME, Alias).
4. Optionally use routing policies: weighted, latency, failover, geolocation.

## Hands-on steps
Not included on purpose, because this service costs money. The **How it works** section above lists the setup flow for reference.

## Common mistakes
- Using a CNAME at the domain apex (use an Alias).
- TTL too long before a change.
- Forgetting to update the name servers at the domain registrar.
- Private hosted zone not associated with the VPC.

## Cheaper or free alternatives
- Another DNS provider.
- Hosts file or service discovery (Cloud Map) for internal service names.

## Cost note
**Paid. Theory only.** Monthly fee per hosted zone plus per million queries; domain registration is separate. See the [Route 53 pricing page](https://aws.amazon.com/route53/pricing/).

Monthly fee per hosted zone plus per million queries. Domain registration is a separate yearly charge.

## Interview questions
**Q: CNAME vs Alias?**  
A: CNAME cannot be used at the apex and counts as a normal query. Alias works at the apex and points to AWS resources.

**Q: What is a private hosted zone?**  
A: DNS records visible only inside the VPCs you associate with it.

---
[Previous: Elastic Load Balancing (ALB, NLB, GWLB)](../19-elastic-load-balancing/README.md) | [Next: VPC Flow Logs](../21-vpc-flow-logs/README.md)
