## How the components connect
User (browser)
      |
      | HTTP (port 80)
      |
EC2 Instance (Ubuntu on AWS)
      |
      | Security Group: ports 80 + 22 open
      |
  Docker Engine
  ┌─────────────────────────────────┐
  │                                 │
  │  WordPress          MySQL       │
  │  container   ──►   container    │
  │  (port 80)        (port 3306)   │
  │       │                │        │
  └───────┼────────────────┼────────┘
          │                │
          │         writes data to
          │                │
          │         EBS Volume
          │         /mnt/mysql-data
          │         (persistent disk)
          │
          └── backup.sh ──► S3 Bucket

## Why is EBS used for MySQL data instead of storing it inside the container?

When a Docker container is deleted, restarted, or replaced, **everything stored inside it is wiped**.

An EBS (Elastic Block Store) volume is a separate, persistent hard drive that lives independently of any container or even the EC2 instance itself. By mapping MySQL's data directory to `/mnt/mysql-data` on the EBS volume, my database survives container restarts.

---

## Which ports should be open in your security group, and why?

I need to open two ports:

**Port 80 (HTTP)** — This is how users access my WordPress site in their browser. Without it, no one can visit the site.

**Port 22 (SSH)** — This is how i connect to the server to manage it (run scripts, troubleshoot, etc.).

Security risks to be aware of:Currently my Port 22 open to the entire internet (0.0.0.0/0) means anyone in the world can attempt to log in via SSH. 

---

## What would break if your EC2 instance crashed right now?

My MySQL data would survive, because it's stored on the EBS volume which exists independently of the instance. Your backup files in S3 would also be safe since S3 is completely separate from your server.

The running WordPress and MySQL containers would be lost and would stop immediately..

---

## What would you change if this needed to handle 100× more users?
If my application needed to handle 100x more users, I would need to provision more EC2 instances and have a load balancer, so traffic is spread across multiple servers.