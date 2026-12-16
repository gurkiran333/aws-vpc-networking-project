# Amazon CloudFront (CDN)  
**🔴 Paid (theory only)**

> **In one line:** A global content delivery network (CDN). It caches your content close to users so it loads faster.

## What is it?
CloudFront is a content delivery network. It caches your content in edge locations around the world so users get it faster.

## Why does it exist?
Serving every request from one region is slow for faraway users and puts load on your servers. CloudFront keeps copies of your content in hundreds of edge locations, so most requests are answered nearby, quickly and cheaply.

## When should you use it?
- Static websites (S3 + CloudFront).
- Global audiences, images, videos and downloads.
- You want HTTPS, DDoS protection (Shield Standard) and WAF in front of your origin.
- Reducing load on your origin servers.

## When should you NOT use it?
- Internal-only apps used from one office.
- TCP/UDP non-HTTP traffic (use Global Accelerator).

## Key benefits
- Lower latency worldwide.
- Less load and lower cost on the origin.
- Built-in protection against DDoS (Shield Standard) and integration with WAF.
- Free HTTPS certificates from ACM.

## Key concepts
| Term | Meaning |
|---|---|
| **Distribution** | A CloudFront configuration with its domain name. |
| **Origin** | Where the original content lives (S3 bucket, ALB, custom server). |
| **Edge location** | A data centre close to users that caches content. |
| **Cache behaviour / TTL** | Rules that decide what is cached and for how long. |
| **Origin Access Control (OAC)** | Lets CloudFront read a private S3 bucket so the bucket need not be public. |
| **Invalidation** | Forces edge locations to drop cached copies. |

## Real-world example
Speeding up websites, videos and downloads, and protecting origins from direct traffic.

**Scenario:** A portfolio website sits in a private S3 bucket. CloudFront serves it over HTTPS from the nearest edge location, and users in Delhi and London both get fast loads.

## Diagram
```mermaid
flowchart LR
  U["User"] --> E["CloudFront Edge (cache)"] -->|"cache miss"| O["Origin: S3 or ALB"]
```

## How it works
1. Create a distribution and set the origin.
2. Users are routed to the nearest edge location.
3. If the file is cached it is returned immediately, otherwise fetched from the origin.
4. Set cache behaviour, HTTPS and optional WAF.

## Hands-on steps
Not included on purpose, because this service costs money. The **How it works** section above lists the setup flow for reference.

## Common mistakes
- Making the S3 bucket public instead of using OAC.
- Seeing stale content and not using invalidations or versioned filenames.
- Forgetting that ACM certificates for CloudFront must be in `us-east-1`.
- Caching personalised responses by mistake.

## Cheaper or free alternatives
- Serve directly from S3 or the load balancer (slower, simpler).
- Global Accelerator for non-cacheable TCP/UDP traffic.

## Cost note
**Not covered hands-on.** CloudFront pricing and free-allowance rules change, so check the [CloudFront pricing page](https://aws.amazon.com/cloudfront/pricing/) before trying it.

CloudFront pricing and free allowances change over time. Check the official pricing page before trying it.

## Interview questions
**Q: How do you keep an S3 origin private behind CloudFront?**  
A: Use Origin Access Control and a bucket policy that allows only CloudFront.

**Q: CloudFront vs Global Accelerator?**  
A: CloudFront caches HTTP content. Global Accelerator speeds up any TCP/UDP traffic and gives static IPs.

---
[Previous: VPC Flow Logs](../21-vpc-flow-logs/README.md) | [Final project](../projects/three-tier-vpc/README.md)
