# AWS Global Accelerator  
**🔴 Paid (theory only)**

> **In one line:** Gives your app two fixed global IP addresses and sends users to the closest healthy region over the AWS backbone.

## What is it?
Gives your app two static anycast IP addresses and routes users over the AWS global network to the nearest healthy endpoint.

## Why does it exist?
The public internet takes variable paths, so users far from your servers can see slow or unstable connections. Global Accelerator brings traffic onto the AWS global network at the nearest edge location and carries it to your app.

## When should you use it?
- Global users and latency-sensitive apps (gaming, VoIP, APIs).
- TCP or UDP apps, not only HTTP.
- You need static IPs that customers can allowlist.
- Fast regional failover without waiting for DNS caches.

## When should you NOT use it?
- Static web content: CloudFront is the better fit.
- All users are in one region and performance is fine.

## Key benefits
- Static anycast IPs.
- Lower latency and jitter.
- Instant health-based failover.
- Traffic dials to shift traffic between regions.

## Key concepts
| Term | Meaning |
|---|---|
| **Accelerator** | The service resource that gives you two static IPs. |
| **Listener** | Ports and protocols it accepts. |
| **Endpoint group** | A set of endpoints in one region, with a traffic dial. |
| **Endpoints** | ALB, NLB, EC2 or Elastic IPs. |
| **Anycast** | The same IP is announced from many edge locations. Users reach the nearest one. |

## Real-world example
Global apps and games that need low latency and fast failover.

**Scenario:** An online game has servers in Mumbai and Frankfurt. Players connect to the same two IPs and are routed to the nearest region. If Mumbai fails, traffic moves to Frankfurt in seconds.

## Diagram
```mermaid
flowchart LR
  U["User"] --> E["Nearest AWS Edge"] --> GA["Global Accelerator<br/>2 static IPs"] --> ALB["ALB / EC2 in best region"]
```

## How it works
1. Create an accelerator (you get 2 static IPs).
2. Add a listener (ports and protocol).
3. Add endpoint groups per region with health checks.
4. Traffic enters at the nearest edge location and travels on the AWS backbone.

## Hands-on steps
Not included on purpose, because this service costs money. The **How it works** section above lists the setup flow for reference.

## Common mistakes
- Using it for cacheable content (CloudFront is cheaper and caches).
- Forgetting health checks on endpoints.
- Not planning for the fixed hourly fee.

## Cheaper or free alternatives
- CloudFront (module 22) for caching content.
- Route 53 latency or failover routing (module 20).

## Cost note
**Paid. Theory only.** Hourly fee per accelerator plus data transfer premium. See the [Global Accelerator pricing page](https://aws.amazon.com/global-accelerator/pricing/).

Fixed hourly fee per accelerator plus a data-transfer premium per GB.

## Interview questions
**Q: Global Accelerator vs CloudFront?**  
A: CloudFront caches content at the edge. Global Accelerator does not cache. It routes TCP/UDP traffic faster to your endpoints and gives static IPs.

**Q: What is anycast?**  
A: One IP advertised from multiple locations so users reach the nearest.

---
[Previous: AWS Network Firewall](../17-network-firewall/README.md) | [Next: Elastic Load Balancing (ALB, NLB, GWLB)](../19-elastic-load-balancing/README.md)
