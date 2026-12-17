# Complete Request Workflow on AWS: From Browser to Database

This document follows **one HTTPS request** from the moment a user types a URL until the response comes back. It covers **every networking service** on the way (free and paid), the **checks** done at each step, and the **errors** you will see in real projects with their solutions.

**Legend:** 🟢 Free | 🟡 Small or conditional cost | 🔴 Paid

> AWS pricing and free-tier rules change and differ by account. Verify on the [AWS pricing pages](https://aws.amazon.com/pricing/).

---

## 1. The 60-second story (use this to explain it to anyone)

1. The user types `https://www.example.com`. The browser asks **DNS** for the IP address.
2. DNS reaches **Route 53**, which checks its records and health checks and answers with an IP address.
3. The browser opens a secure **HTTPS (TLS)** connection to that IP, which is a **CloudFront** edge location.
4. **AWS WAF** (attached to CloudFront) inspects the request and blocks bad traffic. **Shield Standard** absorbs DDoS attacks.
5. If the content is not cached, CloudFront forwards the request to the origin: the **Application Load Balancer (ALB)** inside our **VPC**.
6. The request enters the VPC through the **Internet Gateway**, passes the **Network ACL** and **route table** rules of the **public subnet**, and the ALB's **security group**.
7. The ALB picks a **healthy** application server in one of the **two AZs** and forwards the request to the **private subnet**.
8. The **security group** of the app EC2 allows traffic only from the ALB. The app runs the business logic.
9. The app reads the **database** (RDS Multi-AZ) and **S3** (through a free gateway endpoint). Outbound internet calls go through a **NAT Gateway**.
10. The response returns along the same path, CloudFront may cache it, and the browser shows the page.

---

## 2. Important correction: where does WAF sit?

WAF is **not** a separate box that sits between the browser and the Internet Gateway. AWS WAF is a **feature attached to** a service. There are two common patterns:

| Pattern | Where WAF runs | Request order |
|---|---|---|
| **A. CloudFront + WAF** (used in this document) | At the CloudFront edge, **before** traffic reaches your VPC | Browser, Route 53 answer, CloudFront with WAF, Internet Gateway, VPC |
| **B. ALB + WAF** (no CloudFront) | On the ALB, **after** the traffic has entered the VPC | Browser, Route 53 answer, Internet Gateway, public subnet, ALB with WAF |

Pattern A matches the flow "browser, WAF, internet gateway". Pattern B is simpler and cheaper but bad traffic reaches your VPC edge before WAF blocks it.

Related notes:
- A WAF web ACL for CloudFront and the ACM certificate for CloudFront must both be created in **`us-east-1`**.
- Even in Pattern A, lock the ALB so only CloudFront can reach it (see Phase 7).

---

## 3. Big picture architecture

```mermaid
flowchart TB
  U["User Browser"] --> DNS["Route 53<br/>DNS + health checks"]
  U --> CF["CloudFront edge<br/>AWS WAF + Shield + ACM cert"]
  CF --> IGW["Internet Gateway"]
  subgraph VPC["VPC 10.0.0.0/16"]
    subgraph PUBLIC["Public subnets in AZ-a and AZ-b - public-nacl, public-rt"]
      ALB["Application Load Balancer<br/>alb-sg"]
      NATA["NAT Gateway AZ-a"]
      NATB["NAT Gateway AZ-b"]
    end
    subgraph PRIVATE["Private subnets in AZ-a and AZ-b - private-nacl, private-rt"]
      ASG["Auto Scaling group<br/>App EC2 in both AZs<br/>app-sg"]
    end
    subgraph DBT["DB subnets in AZ-a and AZ-b - db-sg"]
      RDS["RDS Multi-AZ<br/>primary and standby"]
    end
    EP["S3 Gateway Endpoint"]
    IEP["Interface Endpoints"]
  end
  IGW --> ALB
  ALB --> ASG
  ASG --> RDS
  ASG --> EP --> S3["Amazon S3"]
  ASG --> IEP --> SM["Secrets Manager and SSM"]
  ASG --> NATA --> IGW
  ASG --> NATB --> IGW
  CW["CloudWatch + Flow Logs + WAF logs"] -.-> VPC
```

---

## 4. Request lifecycle (sequence)

```mermaid
sequenceDiagram
  autonumber
  participant B as Browser
  participant RES as DNS Resolver
  participant R53 as Route 53
  participant CF as CloudFront and WAF
  participant IGW as Internet Gateway
  participant NACL as Network ACL
  participant ALB as Load Balancer
  participant APP as App EC2
  participant DB as RDS Multi-AZ
  participant S3 as S3 via Endpoint
  B->>RES: Where is www.example.com
  RES->>R53: Ask authoritative name server
  R53->>R53: Check record, routing policy, health check
  R53-->>RES: Alias answer with CloudFront IPs
  RES-->>B: IP address, cached for TTL
  B->>CF: TCP connect and TLS handshake
  B->>CF: HTTPS request
  CF->>CF: AWS WAF rules, Allow or Block
  CF->>CF: Cache lookup, a hit is answered here
  CF->>IGW: Cache miss, request to ALB public IP
  IGW->>NACL: Public IP translated to private IP
  NACL->>ALB: public-nacl allows, local route, alb-sg allows
  ALB->>ALB: TLS offload, listener rule, pick healthy target
  ALB->>NACL: Forward to private subnet
  NACL->>APP: private-nacl allows, app-sg allows from alb-sg
  APP->>DB: Query on port 3306, db-sg allows from app-sg
  DB-->>APP: Result
  APP->>S3: Read or write object via gateway endpoint
  S3-->>APP: Object
  APP-->>ALB: HTTP response
  ALB-->>IGW: Response, security group is stateful, NACL outbound allows
  IGW-->>CF: Response to CloudFront
  CF-->>B: Response, cached if allowed
```

---

## 5. Phase by phase

### Phase 1: DNS resolution (Route 53) 🔴
**What happens**
1. The browser checks its own cache, then the operating system cache and the `hosts` file.
2. If not found, the **recursive resolver** (your ISP, `8.8.8.8` or `1.1.1.1`) is asked.
3. The resolver asks the **root servers**, then the **`.com` TLD servers**, which point to the **Route 53 name servers** of your hosted zone.
4. Route 53 evaluates the record for `www.example.com`.

**Checks done by Route 53**
- **Record type:** usually an **Alias A/AAAA record** pointing to CloudFront (or to the ALB in Pattern B).
- **Routing policy:** simple, weighted, latency, failover, geolocation or multi-value.
- **Health checks:** if the primary endpoint is unhealthy, a **failover** policy answers with the secondary endpoint.
- **TTL:** how long resolvers may cache the answer.

**Result:** the resolver returns IP addresses. For CloudFront these are nearby edge IPs. For an ALB, DNS returns the IPs of the ALB nodes in **each enabled AZ** (this is part of how Multi-AZ works).

**Can fail:** wrong name servers at the registrar, missing record, stale cache. See section 9.

### Phase 2: TCP connection and TLS (ACM) 🟢
- The browser opens a TCP connection to the IP and starts the **TLS handshake**, sending the hostname (SNI).
- The server presents a certificate from **AWS Certificate Manager (ACM)**. Public ACM certificates are free and auto-renew.
- The browser checks that the certificate matches the domain, is not expired and is trusted.
- HTTP on port 80 should **redirect to HTTPS** (CloudFront viewer policy or ALB listener rule).

### Phase 3: Edge protection (CloudFront, WAF, Shield) 🟡 / 🔴 / 🟢
| Service | Role | Cost |
|---|---|---|
| **CloudFront** | CDN. Caches content near users, terminates TLS at the edge | 🟡 Usage-based, check current allowances |
| **AWS WAF** | Inspects HTTP requests with rules and allows, blocks, counts or challenges them | 🔴 Per web ACL, per rule and per request |
| **AWS Shield Standard** | Automatic protection against common DDoS attacks (layer 3 and 4) | 🟢 Free for all customers |
| **Shield Advanced** | Extra DDoS protection, response team and cost protection | 🔴 |

**WAF checks (in priority order)**
1. IP allow list and block list.
2. AWS managed rule groups: IP reputation, core rule set (OWASP top 10 type attacks), SQL injection, known bad inputs.
3. **Rate-based rule**, for example block an IP that sends more than 2,000 requests in 5 minutes.
4. Geo match rules.
5. Bot control (optional paid add-on).

Actions are **Allow**, **Block** (returns `403`), **Count** (log only) and **CAPTCHA / Challenge**.

**Then the cache check:** a **hit** is answered immediately from the edge. A **miss** is forwarded to the origin (the ALB).

### Phase 4: Internet Gateway 🟢
- The request now goes to the ALB's DNS name, which resolves to the **public IPs of the ALB nodes**.
- The **Internet Gateway (IGW)** translates the public IP to the ALB's **private IP** (one-to-one NAT).
- Required: IGW attached to the VPC, ALB is **internet-facing**, ALB sits in **public subnets**.

### Phase 5: Route table 🟢
| Route table | Routes | Used by |
|---|---|---|
| `public-rt` | `10.0.0.0/16` to local, `0.0.0.0/0` to **IGW** | Public subnets (ALB, NAT Gateways) |
| `private-rt` | `10.0.0.0/16` to local, `0.0.0.0/0` to **NAT Gateway** (one per AZ), S3 prefix list to **gateway endpoint** | Private app subnets |
| `db-rt` | `10.0.0.0/16` to local only | DB subnets, no internet at all |

> **Technical note:** inbound traffic from the IGW reaches the ALB through the VPC's local routing. The subnet route table decides the path of traffic **leaving** the subnet, for example the **return traffic** (`0.0.0.0/0` to IGW) and the traffic the ALB sends to the private subnet (`local`). The most specific route always wins.

### Phase 6: Network ACL (subnet firewall) 🟢
NACLs are **stateless**: allow both the request and the reply. Rules are checked from the lowest number up, and the first match wins.

| NACL | Inbound | Outbound |
|---|---|---|
| `public-nacl` | 80 and 443 from the internet, ephemeral ports `1024-65535` for replies | App port to private subnets, ephemeral ports `1024-65535` to the internet |
| `private-nacl` | App port `8080` from public subnet CIDRs, ephemeral ports from the DB and endpoints | Ephemeral ports to public subnets, `3306` to DB subnets, 443 to endpoints and NAT |
| `db-nacl` | `3306` from private subnet CIDRs | Ephemeral ports to private subnet CIDRs |

### Phase 7: Application Load Balancer and its security group 🔴 + 🟢
- **`alb-sg` (security group, 🟢):** allow 80 and 443 from the internet. When using CloudFront, allow only the AWS-managed **CloudFront prefix list** (`com.amazonaws.global.cloudfront.origin-facing`) and add a secret custom header that the ALB checks.
- **Listener rules (🔴 ALB):** HTTPS 443 with the ACM certificate, TLS offload, optional rules by host or path, HTTP 80 redirecting to 443.
- **Target group and health checks:** the ALB sends a health check (for example `GET /health` expecting `200`) to every target and only uses **healthy** ones.
- **Multi-AZ:** the ALB has a node in each AZ. **Cross-zone load balancing** spreads requests across targets in all AZs.
- The ALB opens a **new connection** to the EC2 target and adds the `X-Forwarded-For` header with the client IP.

### Phase 8: Application servers (EC2 + Auto Scaling) 🟡
- EC2 instances live in **private subnets** in both AZs, **without public IPs**, managed by an **Auto Scaling group** 🟢 (you pay for the instances).
- **`app-sg`:** allows the app port (for example `8080`) **only from `alb-sg`**.
- Admin access through **AWS Systems Manager Session Manager** 🟢 instead of opening SSH.
- The app must listen on `0.0.0.0` (not only `localhost`) and answer the health check.

### Phase 9: Data layer 🟡 / 🔴 / 🟢
| Component | How it is reached | Cost |
|---|---|---|
| **RDS Multi-AZ** in DB subnets | `db-sg` allows `3306` only from `app-sg`. A standby in another AZ takes over automatically on failure | 🔴 |
| **Amazon S3** | Through the **gateway endpoint** on `private-rt`, no internet and no NAT | 🟢 endpoint, S3 itself is usage-based |
| **Secrets Manager, SSM, ECR** | Through **Interface Endpoints** (PrivateLink) or NAT | 🔴 |
| **ElastiCache** (optional) | `cache-sg` allows the cache port from `app-sg` | 🔴 |

### Phase 10: Outbound traffic from private subnets
| Need | Solution | Cost |
|---|---|---|
| Call an external API or download patches (IPv4) | **NAT Gateway** in each public subnet, route `0.0.0.0/0` in `private-rt` | 🔴 |
| Reach S3 or DynamoDB | **Gateway endpoint** | 🟢 |
| Reach AWS services privately | **Interface endpoints** | 🔴 |
| Outbound only over IPv6 | **Egress-only Internet Gateway** | 🟢 |

### Phase 11: Response path
- Security groups are **stateful**, so replies are allowed automatically.
- NACLs are **stateless**, so outbound ephemeral ports must be allowed.
- The response goes app, ALB, IGW, CloudFront (cached if the cache policy allows) and then to the browser, which renders the page.

### Phase 12: Monitoring around the request 🟡 / 🔴
| Service | Purpose |
|---|---|
| **CloudWatch metrics and alarms** | ALB `HTTPCode_Target_5XX_Count`, `TargetResponseTime`, `UnHealthyHostCount`, EC2 CPU, RDS storage |
| **ALB access logs** (to S3) | Every request, status code and target |
| **WAF logs / sampled requests** | Why a request was blocked |
| **VPC Flow Logs** 🔴 | Accepted and rejected network flows (security group or NACL problems) |
| **Route 53 health checks** | Endpoint availability from many locations |
| **CloudTrail** | Who changed what (security groups, routes) |

---

## 6. Resilience: Multi-AZ, failover and disaster recovery

```mermaid
flowchart LR
  R["Route 53 failover policy<br/>with health checks"] -->|primary healthy| P["Primary Region<br/>ALB + App + RDS Multi-AZ"]
  R -->|primary unhealthy| D["DR Region<br/>ALB + App warm standby + RDS replica"]
  P -. "data replication" .-> D
```

| Layer | Resilience feature | Cost impact |
|---|---|---|
| DNS | Route 53 health checks and failover or latency routing | 🔴 small |
| Edge | CloudFront origin groups (failover to a second origin) | 🟡 |
| Load balancer | ALB in 2 or more AZs with cross-zone balancing | 🔴 |
| Compute | Auto Scaling group across 2 or more AZs, replaces failed instances | 🟡 more instances |
| Database | RDS Multi-AZ with automatic failover (typically a minute or two) | 🔴 about double DB cost |
| Outbound | One NAT Gateway per AZ | 🔴 doubles NAT cost |
| Storage | S3 stores data across multiple AZs by default | 🟢 |
| Region failure | Second region, Route 53 failover, cross-region replication | 🔴 |
| Whole servers | **AWS Elastic Disaster Recovery (DRS)** continuously replicates servers to a recovery area for fast recovery | 🔴 |

**Disaster recovery strategies (cheapest to fastest):** Backup and restore, Pilot light, Warm standby, Active-active. Define **RTO** (how fast you must recover) and **RPO** (how much data loss is acceptable) first, and **test failover regularly**.

---

## 7. Other entry paths (hybrid and private connectivity)

```mermaid
flowchart LR
  OFF["Office network"] -->|"Site-to-Site VPN or Direct Connect"| TGW["Transit Gateway<br/>or Virtual Private Gateway"]
  REM["Remote user"] -->|"Client VPN"| VPC["VPC"]
  TGW --> VPC
  OV["Other VPC"] -->|"Peering or Transit Gateway"| VPC
  PART["Partner or SaaS"] -->|"PrivateLink"| VPC
  GA["Global users TCP or UDP"] -->|"Global Accelerator"| VPC
  VPC --> NFW["Network Firewall<br/>inspection"]
```

| Path | Service | Cost |
|---|---|---|
| Office to AWS, quick and encrypted | Site-to-Site VPN | 🔴 |
| Office to AWS, dedicated line | Direct Connect | 🔴 |
| Many VPCs and offices in one hub | Transit Gateway | 🔴 |
| Two VPCs | VPC Peering | 🟢 (data transfer charged) |
| Remote employees | Client VPN | 🔴 |
| Private access to partner services | PrivateLink | 🔴 |
| Static IPs and fast global TCP/UDP routing | Global Accelerator | 🔴 |
| Deep traffic inspection and domain filtering | Network Firewall | 🔴 |

---

## 8. Master service table (free and paid)

| # | Service | Where it fits | Cost |
|---|---|---|---|
| 1 | Route 53 | DNS, health checks, failover | 🔴 |
| 2 | ACM (public certificates) | HTTPS certificates | 🟢 |
| 3 | CloudFront | CDN and edge TLS | 🟡 |
| 4 | AWS WAF | Request filtering | 🔴 |
| 5 | Shield Standard | Automatic DDoS protection | 🟢 |
| 6 | Global Accelerator | Static IPs, global routing | 🔴 |
| 7 | VPC | The private network | 🟢 |
| 8 | Subnets (public, private, DB) | Network tiers per AZ | 🟢 |
| 9 | Internet Gateway | Internet entry and exit | 🟢 (public IPv4 charged) |
| 10 | Route tables | Traffic rules | 🟢 |
| 11 | Network ACL | Subnet firewall | 🟢 |
| 12 | Security groups | Instance firewall | 🟢 |
| 13 | Application Load Balancer | Spreads traffic, health checks | 🔴 |
| 14 | EC2 and Auto Scaling | Application servers | 🟡 |
| 15 | RDS Multi-AZ | Database with failover | 🔴 |
| 16 | S3 Gateway Endpoint | Private S3 access | 🟢 |
| 17 | Interface Endpoints (PrivateLink) | Private access to AWS services | 🔴 |
| 18 | NAT Gateway | Outbound internet for private subnets | 🔴 |
| 19 | Egress-only IGW | Outbound-only IPv6 | 🟢 |
| 20 | VPC Peering | Connect two VPCs | 🟢 |
| 21 | Transit Gateway | Hub for many networks | 🔴 |
| 22 | Site-to-Site VPN, Client VPN | Hybrid and remote access | 🔴 |
| 23 | Direct Connect | Dedicated line | 🔴 |
| 24 | Network Firewall | Deep inspection | 🔴 |
| 25 | VPC Flow Logs | Network visibility | 🔴 (delivery charged) |
| 26 | CloudWatch | Metrics, logs, alarms | 🟡 |
| 27 | Systems Manager Session Manager | Admin access without SSH | 🟢 |
| 28 | Elastic Disaster Recovery (DRS) | Server replication for DR | 🔴 |

---

## 9. Errors and solutions (industry standard)

### 9.1 Quick triage by symptom

| What the user sees | What it usually means | Look at |
|---|---|---|
| `DNS_PROBE_FINISHED_NXDOMAIN` | The name does not resolve | Route 53 record, registrar name servers |
| `ERR_CONNECTION_TIMED_OUT` | Packets are **dropped** somewhere | Route table, IGW, NACL, security group |
| `ERR_CONNECTION_REFUSED` | You reached the host, but **nothing listens** on that port | App process, port, listener |
| `NET::ERR_CERT_COMMON_NAME_INVALID` or expired certificate | TLS problem | ACM certificate and domain |
| `403` | Blocked by WAF, geo rule, or access policy | WAF logs, bucket policy |
| `502` | The gateway got a bad answer or no connection from the next hop | App crash, TLS or protocol mismatch |
| `503` | No healthy targets or overload | Target health |
| `504` | The next hop did not answer in time | Slow app or DB, SG or NACL blocking |

**Rule of thumb:** timeout means *dropped* (firewall or route). Refused means *reached but nobody listening*. 5xx means *the request got inside and something behind it failed*.

### 9.2 Troubleshooting order

```mermaid
flowchart TB
  S["Site not opening"] --> Q1{"Does the domain resolve to an IP?"}
  Q1 -->|No| F1["DNS issue: record, name servers, TTL"]
  Q1 -->|Yes| Q2{"Is the certificate valid and matching?"}
  Q2 -->|No| F2["TLS issue: ACM certificate, region, domain"]
  Q2 -->|Yes| Q3{"Blocked with 403?"}
  Q3 -->|Yes| F3["WAF or access policy: check WAF logs, Count mode"]
  Q3 -->|No| Q4{"Timeout or 5xx?"}
  Q4 -->|Timeout| F4["Network: IGW, route table, NACL, security groups, Flow Logs"]
  Q4 -->|5xx| Q5{"Are ALB targets healthy?"}
  Q5 -->|No| F5["Health check path and port, app-sg, app running"]
  Q5 -->|Yes| F6["App or DB: app logs, slow queries, connections, CPU, memory"]
```

### 9.3 DNS and Route 53

| Error | Cause | Solution |
|---|---|---|
| `NXDOMAIN` | Record missing or misspelled, or the registrar points to different name servers than the hosted zone | Add the record, copy the 4 NS values of the hosted zone into the registrar |
| Old IP after a change | Resolvers cache the answer for the TTL | Lower the TTL **before** a migration, wait for the old TTL to expire |
| CNAME not allowed at root domain | DNS rules forbid CNAME at the apex | Use an **Alias** record |
| Failover does not trigger | Health check missing, wrong path or threshold | Attach a health check to the primary record and test it |
| Health check always fails | Security group blocks Route 53 health checker IPs | Allow the Route 53 health checker ranges to the endpoint |
| Private name does not resolve inside the VPC | Private hosted zone not associated, or DNS settings off | Associate the zone with the VPC, enable DNS resolution and hostnames |
| `SERVFAIL` after enabling DNSSEC | DS record at the registrar does not match | Fix or remove the DS record |

### 9.4 TLS and certificates

| Error | Cause | Solution |
|---|---|---|
| Certificate name mismatch | The certificate does not cover the hostname | Request a certificate with the right names (or a wildcard) |
| Certificate stuck in *Pending validation* or expired | The DNS validation record was deleted | Keep the ACM validation CNAME in Route 53 so renewal is automatic |
| CloudFront cannot use the certificate | The certificate is not in `us-east-1` | Request the CloudFront certificate in `us-east-1` |
| `ERR_TOO_MANY_REDIRECTS` | CloudFront talks HTTP to the origin and the ALB redirects HTTP to HTTPS | Set the origin protocol to HTTPS, or fix the redirect logic and `X-Forwarded-Proto` handling |
| Mixed content warning | An HTTPS page loads HTTP resources | Use HTTPS URLs for all resources |

### 9.5 CloudFront and WAF

| Error | Cause | Solution |
|---|---|---|
| `502` from CloudFront | Cannot connect to the origin, or TLS negotiation with the origin fails (certificate name mismatch or expired) | Make the origin certificate valid for the origin domain, check origin protocol and ports |
| `504` from CloudFront | Origin did not answer within the origin response timeout | Fix the slow origin, raise the timeout, check the ALB security group allows CloudFront |
| Users see old content | Cached object not yet expired | Create an **invalidation**, or use versioned file names |
| `403` from an S3 origin | Bucket policy does not allow CloudFront | Use **Origin Access Control** and the matching bucket policy |
| Legitimate users blocked by WAF | A managed rule gives a **false positive** | Deploy new rules in **Count** mode first, review sampled requests and logs, then add exclusions or rule overrides |
| Office users all blocked by a rate rule | Many users share one public NAT IP | Allow-list that IP or raise the rate limit |
| People bypass CloudFront and hit the ALB directly | ALB is open to the world | Allow only the CloudFront prefix list in `alb-sg` and verify a secret header |

### 9.6 Network layer (IGW, route table, NACL, security groups)

| Error | Cause | Solution |
|---|---|---|
| Timeout from the internet to the ALB | IGW not attached, or no `0.0.0.0/0 -> IGW` route in the **public** route table | Attach the IGW, add the route to `public-rt` |
| ALB cannot be reached although routes are right | ALB is in private subnets or is *internal* | Use an **internet-facing** ALB in public subnets |
| Works without NACL, fails with it | NACL missing **ephemeral ports** `1024-65535` or has a deny with a lower number | Add allow rules in both directions and review the rule order |
| One AZ works, the other does not | Route table or NACL association differs between the AZ subnets | Compare associations of both subnets |
| App cannot reach the DB (timeout) | `db-sg` does not allow `app-sg` on `3306`, or NACL blocks it | Add the rule referencing `app-sg`, check NACLs |
| Cannot delete a security group | Another group references it | Remove the reference first, delete in dependency order |
| Peered VPC unreachable | Route missing on one side, or CIDRs overlap | Add routes on **both** sides, use non-overlapping CIDRs |

**Diagnosis tools:** VPC Flow Logs (look for `REJECT`), VPC Reachability Analyzer (small charge per analysis), `curl -v`, `dig` / `nslookup`.

### 9.7 Application Load Balancer

| Error | Cause | Solution |
|---|---|---|
| `503 Service Unavailable` | No registered or healthy targets | Register targets, fix health check path/port/success codes, allow `alb-sg` in `app-sg` |
| `502 Bad Gateway` | App crashed, closed the connection early, or returned an invalid response. A classic cause: the app's keep-alive timeout is **shorter** than the ALB idle timeout | Check app logs, set app keep-alive **higher** than the ALB idle timeout (60s default), confirm protocol and port |
| `504 Gateway Timeout` | The target did not answer within the idle timeout. Slow app or DB, or SG/NACL blocking the ALB | Optimize slow code or queries, scale out, check security groups and NACLs |
| `460` | The client closed the connection before the ALB responded | Check client timeouts and slow responses |
| Targets flip between healthy and unhealthy | Health check too strict or app too slow at startup | Tune interval, thresholds and timeout, use a lightweight `/health` endpoint |
| Uneven traffic across AZs | Cross-zone off, or targets only in one AZ | Enable cross-zone, register targets in all AZs |
| ALB creation fails | Fewer than 2 AZs or not enough free IPs in the subnets | Select subnets in at least two AZs, use sufficiently large subnets |

### 9.8 Application servers and Auto Scaling

| Error | Cause | Solution |
|---|---|---|
| Health check fails but app runs | App binds to `localhost` only | Listen on `0.0.0.0` |
| Instances are killed and replaced in a loop | Health check grace period shorter than app startup time | Increase the grace period, fix the startup issue |
| Intermittent 5xx under load | CPU, memory or disk exhausted | Add alarms, scale on CPU or request count, use larger instances |
| Instance cannot download packages | `private-rt` has no route to NAT or an endpoint | Add the route, check NAT is in a public subnet |
| Scaling out fails | Service quota or no capacity (`InsufficientInstanceCapacity`) | Increase quotas, allow more instance types and AZs |
| `AccessDenied` calling AWS APIs | Missing IAM role permissions | Attach an instance profile with least-privilege permissions |
| Cannot connect by SSH | No public IP by design | Use **Session Manager** instead of opening port 22 |

### 9.9 Database (RDS)

| Error | Cause | Solution |
|---|---|---|
| `Too many connections` | Every request opens a new connection | Use connection pooling or RDS Proxy |
| Connection timeout | Wrong subnet group, `db-sg`, or NACL | Check DB subnet group, `db-sg` source and NACL |
| Errors for a minute after failover | The app keeps using a cached old IP, or connections broke | Respect DNS TTL, add retry logic with backoff |
| Slow queries, high latency | Missing indexes, undersized instance | Use Performance Insights, add indexes, scale up |
| Storage full | No monitoring | Alarm on `FreeStorageSpace`, enable storage autoscaling |
| Database exposed to the internet | *Publicly accessible* enabled | Keep it off, place the DB in private DB subnets |

### 9.10 NAT, endpoints and outbound access

| Error | Cause | Solution |
|---|---|---|
| Private instance has no internet | No `0.0.0.0/0 -> NAT` route, or NAT placed in a private subnet | Add the route, put NAT in a **public** subnet with an Elastic IP |
| `ErrorPortAllocation` metric rising | Too many simultaneous connections to the same destination | Spread across more NAT Gateways or IPs, reuse connections |
| High, surprising NAT bill | S3 or DynamoDB traffic goes through NAT, or cross-AZ NAT traffic | Add the **gateway endpoint**, use one NAT per AZ |
| `AccessDenied` for S3 through the endpoint | Endpoint policy or bucket policy restricts access (`aws:SourceVpce`) | Review both policies |
| S3 still uses the internet | Endpoint not associated with `private-rt` | Associate the route table, check the `pl-xxxx` route |
| Interface endpoint name resolves to a public IP | Private DNS disabled on the endpoint | Enable Private DNS (VPC DNS settings must be on) |
| Endpoint connection fails | Endpoint security group does not allow `443` from the app | Allow `443` from `app-sg` |

### 9.11 Multi-AZ and disaster recovery

| Error | Cause | Solution |
|---|---|---|
| Outage when one AZ fails | All targets in one AZ, or the single NAT is in the failed AZ | Run targets in 2+ AZs, one NAT per AZ |
| DR region does not take over | No health check, high TTL, or DR stack never tested | Add health checks, lower TTL, run regular failover tests |
| Data missing after failover | Replication lag | Use synchronous replication in-region (Multi-AZ), choose cross-region replication with a known RPO |
| DR environment out of date | Infrastructure created by hand | Build with **CloudFormation or Terraform** and deploy to both regions |

### 9.12 Cost surprises

| Surprise | Why | Fix |
|---|---|---|
| NAT Gateway bill | Hourly charge plus data processing | Use endpoints, delete unused NATs, one per AZ only if needed |
| Public IPv4 charges | Every public IPv4 is billed per hour | Remove unused Elastic IPs and public IPs, use IPv6 or private design |
| Cross-AZ data transfer | Traffic between AZs is billed per GB | Keep chatty components in the same AZ when possible |
| Idle load balancer | Billed hourly even without traffic | Delete test ALBs |
| Flow Logs and WAF logs storage | Log volume grows quickly | Filter, set retention, send to S3 |

---

## 10. Industry best-practice checklist

**Security**
- [ ] HTTPS everywhere, HTTP redirects to HTTPS, TLS 1.2 or newer
- [ ] WAF managed rules plus a rate-based rule (start in Count mode)
- [ ] Only CloudFront can reach the ALB
- [ ] App and DB servers in private subnets, no public IPs
- [ ] Security groups reference other security groups (`web` to `app` to `db`)
- [ ] No SSH open to `0.0.0.0/0`, use Session Manager
- [ ] Least-privilege IAM roles for EC2

**Reliability**
- [ ] At least two AZs for every tier
- [ ] ALB health checks and Auto Scaling health replacement
- [ ] RDS Multi-AZ and automated backups
- [ ] Route 53 health checks and a tested failover plan
- [ ] Retry logic with backoff in the application

**Operations**
- [ ] CloudWatch alarms for 5xx, latency, unhealthy hosts and database storage
- [ ] Access logs and WAF logs enabled, Flow Logs where needed
- [ ] Infrastructure as Code (CloudFormation or Terraform)
- [ ] Tags on everything and billing alerts set
- [ ] Regular game days: break something on purpose and verify recovery

---

## 11. Explain it in an interview

> "A user types the URL. DNS resolves it through Route 53, which can use health checks and failover. The browser connects to CloudFront over TLS using an ACM certificate. WAF filters malicious requests and Shield absorbs DDoS. On a cache miss, CloudFront calls our ALB through the Internet Gateway into the public subnets. The public NACL and route table allow it, and the ALB security group accepts only CloudFront. The ALB sends the request to a healthy EC2 instance in a private subnet in one of two AZs. The app security group accepts traffic only from the ALB. The app uses a Multi-AZ RDS database through a database-only security group, reads S3 through a free gateway endpoint, and reaches the internet only through NAT. The response returns the same way, and CloudWatch, access logs and Flow Logs let us debug every step."

---

## 12. Where to learn each service in this repo

| Topic | Repo module |
|---|---|
| VPC, Subnets, Route Tables | `01-vpc`, `02-subnets`, `03-route-tables` |
| Internet Gateway | `04-internet-gateway` |
| Security Groups, NACL | `05-security-groups`, `06-network-acl` |
| S3 Gateway Endpoint | `07-vpc-endpoints-gateway` |
| NAT, PrivateLink | `11-nat-gateway`, `12-interface-endpoints-privatelink` |
| Transit Gateway, VPN, Direct Connect | `13`, `14`, `15`, `16` |
| Network Firewall, Global Accelerator | `17`, `18` |
| Load Balancers, Route 53, Flow Logs, CloudFront | `19`, `20`, `21`, `22` |
| Hands-on build | `END-TO-END-BUILD-GUIDE.md` |
