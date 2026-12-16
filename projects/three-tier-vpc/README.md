# Final Project: Three-Tier, Multi-AZ VPC

**🟢 Free networking components.** This project combines modules 01 to 07 into one real-world design that spans **two Availability Zones**.

## Goal
Build a VPC with three layers, each copied into two AZs:
- **Public tier:** web servers reachable from the internet
- **Private tier:** app servers, no direct internet access
- **Database tier:** most isolated, only the app tier can reach it

> New to the idea? Read [Single AZ vs Multi-AZ](../../docs/single-vs-multi-az.md) first.

## Architecture
```mermaid
flowchart TB
  U["User"] --> IGW["Internet Gateway"]
  subgraph VPC["VPC 10.0.0.0/16"]
    subgraph AZA["Availability Zone A"]
      PA["Public subnet 10.0.1.0/24<br/>web-sg"]
      RA["Private subnet 10.0.2.0/24<br/>app-sg"]
      DA["DB subnet 10.0.3.0/24<br/>db-sg"]
    end
    subgraph AZB["Availability Zone B"]
      PB["Public subnet 10.0.11.0/24<br/>web-sg"]
      RB["Private subnet 10.0.12.0/24<br/>app-sg"]
      DBB["DB subnet 10.0.13.0/24<br/>db-sg"]
    end
    EP["S3 Gateway Endpoint"]
  end
  IGW --> PA
  IGW --> PB
  PA --> RA --> DA
  PB --> RB --> DBB
  RA --> EP
  RB --> EP
  EP --> S3["Amazon S3"]
```

## Subnet plan

| Tier | AZ-a | AZ-b | Route table |
|---|---|---|---|
| Public | `public-subnet-a` `10.0.1.0/24` | `public-subnet-b` `10.0.11.0/24` | `public-rt` |
| Private | `private-subnet-a` `10.0.2.0/24` | `private-subnet-b` `10.0.12.0/24` | `private-rt` |
| Database | `db-subnet-a` `10.0.3.0/24` | `db-subnet-b` `10.0.13.0/24` | `private-rt` |

Only **two** route tables are needed, because every subnet of the same type behaves the same way.

## Traffic flow
1. The user opens the web server's public IP in a browser.
2. The request enters through the Internet Gateway, then `public-rt`, then `web-sg`.
3. The web server talks to the app tier using private IPs (allowed by `app-sg`).
4. The app tier talks to the database (allowed by `db-sg`).
5. The app tier reads S3 through the gateway endpoint, with no internet and no NAT Gateway.

## Why two AZs?
If AZ-a has a problem, anything you run in AZ-b keeps working. The network layout (subnets, route tables, security groups) is **free**, so there is no reason not to design it this way. The extra cost only appears when you **run servers** in both AZs.

## Build steps
Create resources in this order. Each step links to the module with detailed clicks.

| Step | What to create | Module |
|---|---|---|
| 1 | VPC `three-tier-vpc` with CIDR `10.0.0.0/16` | [01](../../01-vpc/README.md) |
| 2 | Six subnets (table above), 3 in AZ-a and 3 in AZ-b | [02](../../02-subnets/README.md) |
| 3 | Internet gateway `demo-igw`, attach to the VPC | [04](../../04-internet-gateway/README.md) |
| 4 | Route tables: `public-rt` (with `0.0.0.0/0` to IGW) for both public subnets, `private-rt` for the four private and DB subnets | [03](../../03-route-tables/README.md) |
| 5 | Security groups: `web-sg` (80 from anywhere, 22 from your IP), `app-sg` (8080 from `web-sg`), `db-sg` (3306 from `app-sg`) | [05](../../05-security-groups/README.md) |
| 6 | Optional NACL for the public subnets | [06](../../06-network-acl/README.md) |
| 7 | S3 gateway endpoint attached to `private-rt` | [07](../../07-vpc-endpoints-gateway/README.md) |

## Optional: test with a web server (small cost)
Launching EC2 can cost money, including the public IPv4 address. Do this only if you accept that, and **terminate it within minutes**. One test server in `public-subnet-a` is enough to prove the setup works.

1. **EC2 > Launch instance**. Name `web-server`, Amazon Linux 2023, the smallest instance type eligible for your account's free tier.
2. Network settings: VPC `three-tier-vpc`, subnet `public-subnet-a`, **Auto-assign public IP: Enable**, security group `web-sg`.
3. Under **Advanced details > User data** paste:
```bash
#!/bin/bash
dnf install -y httpd
echo "<h1>Hello from my three-tier VPC</h1>" > /var/www/html/index.html
systemctl enable --now httpd
```
4. Launch, wait for **2/2 checks passed**, then open `http://<public-ip>` in your browser.

> In a real production setup you would run one web server in **each** public subnet behind an Application Load Balancer (see [module 19](../../19-elastic-load-balancing/README.md), theory only).

## Verify (no EC2 needed)
- Both public subnets are associated with `public-rt`, which has `0.0.0.0/0` to the IGW.
- All four private and DB subnets are associated with `private-rt`, which has **no** IGW route.
- `private-rt` has the S3 prefix list route to the endpoint.
- `db-sg` allows 3306 only from `app-sg`.

## Cleanup (important)
1. Terminate the EC2 instance and wait until it shows **Terminated**.
2. Release any Elastic IP.
3. Delete the S3 gateway endpoint.
4. Delete the `0.0.0.0/0` route, then detach and delete the IGW.
5. Delete security groups (`db-sg`, `app-sg`, `web-sg`), custom NACL, all 6 subnets and the route tables.
6. Delete the VPC.
7. Check **EC2 > Instances**, **Volumes** and **Elastic IPs** are empty.

## What this project shows
- Network design with public, private and isolated tiers
- High-availability thinking (two AZs)
- Least-privilege security group rules
- Private access to S3 without NAT Gateway (cost-aware design)
- Safe cleanup habits
