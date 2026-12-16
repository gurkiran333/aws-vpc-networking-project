# Elastic Load Balancing (ALB, NLB, GWLB)  
**🔴 Paid (theory only)**

> **In one line:** Spreads incoming traffic across several servers and removes unhealthy ones automatically.

## What is it?
A load balancer spreads incoming traffic across multiple targets (EC2, containers, IPs). ALB works at layer 7 (HTTP), NLB at layer 4 (TCP/UDP), GWLB for firewall appliances.

## Why does it exist?
A single server is a single point of failure and has limited capacity. A load balancer gives your users one address, shares the traffic over many servers in different AZs, and keeps the site up when a server fails.

## When should you use it?
- Any production web app or API.
- You use Auto Scaling.
- You want HTTPS termination in one place.
- You need zero-downtime deployments.

## When should you NOT use it?
- Tiny labs or a single hobby server.
- Pure serverless apps behind API Gateway or Lambda URLs.

## Key benefits
- High availability across AZs.
- Automatic health checks.
- Integrates with Auto Scaling, ACM certificates and WAF.
- Managed, no software to maintain.

## Key concepts
| Term | Meaning |
|---|---|
| **ALB (Application)** | Layer 7. HTTP/HTTPS, path and host routing. |
| **NLB (Network)** | Layer 4. TCP/UDP, extreme performance, static IPs. |
| **GWLB (Gateway)** | Layer 3. For third-party firewall and inspection appliances. |
| **Listener** | Port and protocol the load balancer accepts. |
| **Target group** | The set of servers that receive traffic, with health checks. |
| **Internet-facing vs internal** | Public load balancer or private one inside the VPC. |

## Real-world example
Almost every production web application.

**Scenario:** An online store runs 4 web servers across 2 AZs behind an ALB. If one server crashes, the ALB stops sending it traffic. During a sale, Auto Scaling adds servers and the ALB starts using them.

## Diagram
```mermaid
flowchart LR
  U["Users"] --> LB["Application Load Balancer"]
  LB --> T1["EC2 AZ-a"]
  LB --> T2["EC2 AZ-b"]
```

## How it works
1. Create a target group and register instances.
2. Create the load balancer in at least two public subnets.
3. Add a listener (for example HTTP 80) that forwards to the target group.
4. Health checks remove unhealthy targets automatically.

## Hands-on steps
Not included on purpose, because this service costs money. The **How it works** section above lists the setup flow for reference.

## Common mistakes
- Subnets in only one AZ (ALB needs at least two).
- Target security group does not allow the load balancer's security group.
- Wrong health check path, so all targets look unhealthy.
- Putting an internet-facing load balancer in private subnets.

## Cheaper or free alternatives
- A single EC2 with an Elastic IP for tiny projects (no high availability).
- API Gateway for serverless APIs.

## Cost note
**Paid. Theory only.** Hourly charge plus usage (LCUs). See the [ELB pricing page](https://aws.amazon.com/elasticloadbalancing/pricing/).

Charged per hour plus usage (LCUs). Even an idle load balancer costs money every hour.

## Interview questions
**Q: ALB vs NLB?**  
A: ALB works at layer 7 with HTTP routing. NLB works at layer 4 with TCP/UDP and very high performance.

**Q: Why do health checks matter?**  
A: They remove failed targets from rotation automatically.

---
[Previous: AWS Global Accelerator](../18-global-accelerator/README.md) | [Next: Amazon Route 53 (DNS)](../20-route-53/README.md)
