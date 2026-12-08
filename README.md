# 🛡️ Network Security Fundamentals: Port Scanning, Packet Capture and Host Firewall Hardening

![Platform](https://img.shields.io/badge/Platform-Azure-0078D4)
![Target](https://img.shields.io/badge/Target-Ubuntu%2024.04.5%20LTS-E95420)
![Workstation](https://img.shields.io/badge/Workstation-Kali%20Linux-557C94)
![Assessment](https://img.shields.io/badge/Assessment-Authorized%20Lab-2EA44F)

A controlled and authorized network security assessment of an Azure-hosted Ubuntu server, carried out as part of the **Bincom Cybersecurity Internship** onboarding activities.

---

## 📑 Table of Contents

- [Project Overview](#-project-overview)
- [Objectives](#-objectives)
- [Assessment Environment](#-assessment-environment)
- [Stage 1: Network Reconnaissance and Service Enumeration](#-stage-1-network-reconnaissance-and-service-enumeration)
- [Stage 2: Packet Capture and Protocol Analysis](#-stage-2-packet-capture-and-protocol-analysis)
- [Stage 3: Firewall Hardening, Validation and Investigation](#-stage-3-firewall-hardening-validation-and-investigation)
- [Repository Structure](#-repository-structure)
- [Conclusion](#-conclusion)

---

## 📌 Project Overview

The assessment focused on network reconnaissance, service enumeration, packet capture and protocol analysis, host-based firewall configuration, and security validation.

Kali Linux was used as the testing workstation, and an Azure-hosted Ubuntu Server 24.04.5 LTS was the target environment.

## 🎯 Objectives

- Identify externally accessible network ports and locally running services.
- Perform network reconnaissance and service enumeration using Nmap.
- Capture and analyse network traffic using tcpdump and Wireshark.
- Examine the differences between plaintext HTTP and encrypted HTTPS traffic.
- Configure and verify UFW on the Azure Ubuntu server.
- Implement SSH rate limiting and restrict SSH access through Azure Network Security Groups.
- Validate firewall behaviour using a controlled network namespace.
- Investigate an externally reported open TCP port 587.
- Document findings, configurations, test results and supporting evidence.

## 🧪 Assessment Environment

| Component | Details |
|---|---|
| Testing workstation | Kali Linux |
| Target environment | Azure Virtual Machine |
| Target operating system | Ubuntu Server 24.04.5 LTS |
| Network scanning | Nmap |
| Packet capture | tcpdump |
| Packet analysis | Wireshark 4.6.6 |
| Host firewall | UFW |
| Network security | Azure Network Security Group (NSG) |
| Additional tools | Docker CLI, iptables, curl |
| Assessment type | Controlled and authorized lab assessment |

---

## 🔍 Stage 1: Network Reconnaissance and Service Enumeration

### 1.1 Objective

Identify externally visible network services and determine which TCP ports were accessible on the server. Nmap was used for TCP port scanning, service detection and operating system identification.

### 1.2 Network Scanning

```bash
# Full TCP SYN scan
sudo nmap -sS -Pn -p- <TARGET_IP>

# Service and version detection
sudo nmap -sV -sC -Pn <TARGET_IP>

# Operating system detection
sudo nmap -O -Pn <TARGET_IP>

# Aggressive scan
sudo nmap -A -Pn <TARGET_IP>
```

The scan results were saved as text files for documentation and verification.

### 1.3 Reconnaissance Findings

The initial full TCP scan reported two open ports and 65,533 filtered ports.

| Port | Nmap service label | Observation |
|---|---|---|
| 22/tcp | SSH | Open |
| 587/tcp | Submission | Reported open by Nmap |

- Port 22 was identified as SSH, running `OpenSSH 9.6p1 Ubuntu 3ubuntu13.20`.
- Port 587 was labelled `submission`. However, further identification attempts did not establish an SMTP connection or confirm a running SMTP service.

> **Note:** The later before-and-after firewall scans targeted ports 22, 80, 3389 and 587 only. They were not full-range TCP scans.

### 1.4 Server-Side Service Verification

```bash
sudo ss -lntp
```

The December 8, 2026 service snapshot identified:

- SSH listening on TCP port 22.
- Apache listening on TCP port 80.
- XRDP listening on TCP port 3389.
- CUPS listening on localhost port 631.
- No local listener on TCP port 587.

An externally reported open port therefore does not automatically establish that an application is listening locally on the server.

The later snapshot also recorded Docker and containerd as running services. The container listing showed a DVWA container in an **exited** state.

### 1.5 Outcome

This stage established a baseline of externally visible ports and locally listening services for the following stages.

📂 **Evidence:** [`stage1/`](stage1/)

---

## 📡 Stage 2: Packet Capture and Protocol Analysis

### 2.1 Objective

Capture and analyse traffic to understand TCP communication, SSH session establishment and the security differences between HTTP and HTTPS. Packets were captured with tcpdump and inspected in Wireshark.

### 2.2 SSH Traffic Capture

```bash
sudo tcpdump -i any -nn 'host <TARGET_IP> and (tcp port 22 or tcp port 587)' -w azure_traffic.pcap
```

Wireshark display filter:

```text
tcp.port == 22
```

The capture contained **109 packets** and **four SSH sessions**, showing:

- TCP three-way handshake activity.
- SSH version exchange.
- SSH key exchange activity.
- Encrypted SSH traffic.
- TCP acknowledgements and retransmissions.
- Connection termination using FIN/ACK packets.

| Host | SSH version banner |
|---|---|
| Kali workstation | `OpenSSH 10.3p1 Debian-5` |
| Ubuntu server | `OpenSSH 9.6p1 Ubuntu-3ubuntu13.20` |

### 2.3 HTTP Plaintext Authentication Test

A temporary HTTP service was hosted on `127.0.0.1:8081`, and a simulated login request was captured with tcpdump.

- **Capture file:** `http_plaintext.pcap`
- **Wireshark filter:** `http`

The HTTP form data, including the simulated login values, was readable in plaintext. This illustrates the risk of transmitting authentication information over unencrypted HTTP.

### 2.4 HTTPS Encrypted Authentication Test

A temporary HTTPS service was hosted on `127.0.0.1:8443` using a self-signed certificate, and a simulated login request was captured.

- **Capture file:** `https_encrypted.pcap`

TLS communication was visible, but unlike the HTTP test, the application data was not readable.

### 2.5 HTTP and HTTPS Comparison

| Feature | HTTP | HTTPS |
|---|---|---|
| Transport protection | No TLS encryption | TLS encryption |
| Application data visibility | Readable in plaintext | Encrypted |
| Authentication data exposure | Can be exposed in transit | Protected by TLS when correctly configured |
| Default port | 80 | 443 |
| Security | Not suitable for sensitive information without additional protection | Provides encrypted transport |

### 2.6 Outcome

This stage demonstrated TCP communication, SSH session establishment and why HTTPS should be used for authentication and other sensitive data. PCAP files, packet summaries and payload inspection results were retained as evidence.

📂 **Evidence:** [`stage2/`](stage2/) and [`stage3/http-auth-lab/`](stage3/http-auth-lab/)

---

## 🔥 Stage 3: Firewall Hardening, Validation and Investigation

### 3.1 Objective

Secure the server through host firewall configuration, SSH protection, Azure network restrictions and controlled validation, and investigate the open port 587 result.

### 3.2 Initial Firewall Assessment

```bash
sudo ufw status verbose
```

The firewall was initially **inactive**.

During the December 8 baseline test, UFW was temporarily disabled to compare external scan results while the Azure NSG remained active. UFW was then re-enabled and its final configuration verified.

### 3.3 UFW Configuration

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw default deny routed
sudo ufw --force delete allow 80/tcp
sudo ufw limit 22/tcp
sudo ufw --force enable
sudo ufw status verbose
```

The earlier unrestricted HTTP and SSH allowances were removed during configuration review.

### 3.4 SSH Rate Limiting

`sudo ufw limit 22/tcp` was applied to reduce the risk of repeated connection attempts and automated brute-force activity.

The final status showed:

- Default incoming policy: **Deny**
- Default outgoing policy: **Allow**
- Default routed policy: **Deny**
- TCP port 22: **LIMIT IN** (IPv4 and IPv6)
- No inbound HTTP port 80 allowance

### 3.5 Azure NSG SSH Restriction

Azure NSG rules were reviewed and SSH access was restricted at the network level.

| Control | Purpose |
|---|---|
| Azure NSG restriction | Controls which source addresses can reach SSH through the Azure network boundary |
| UFW rate limiting | Rate limits incoming SSH connections at the host firewall |

Together, these provide layered protection for remote administration.

### 3.6 Final Firewall Policy

| Traffic or service | Final policy |
|---|---|
| Incoming connections | Denied by default |
| Outgoing connections | Allowed by default |
| Routed traffic | Denied by default |
| SSH (TCP 22) | Rate limited |
| HTTP (TCP 80) | No inbound UFW allowance |
| XRDP (TCP 3389) | No inbound UFW allowance |
| Other unsolicited inbound traffic | Denied by default |

Apache and XRDP were listening locally, but that does not mean external connections are permitted. The firewall policy and Azure network controls determine whether traffic can reach them.

### 3.7 Firewall Validation Using a Network Namespace

External scans did not clearly show the effect of UFW because external filtering could influence the results. A temporary network namespace was therefore created on the server.

| Component | Address |
|---|---|
| Host-side virtual interface | `10.10.10.1/24` |
| Scanner namespace interface | `10.10.10.2/24` |
| Test service | TCP port 8000 |

Connectivity was verified, and a temporary TCP service was started on port 8000.

**Test 1: Allow rule active**

```bash
sudo ufw allow from 10.10.10.2 to any port 8000 proto tcp
```

**Test 2: Allow rule removed**

The temporary rule was removed and the same Nmap scan repeated from the namespace.

### 3.8 Validation Results

| Test condition | Nmap result |
|---|---|
| Temporary allow rule active | Port 8000 **open** |
| Temporary allow rule removed | Port 8000 **filtered** |

This directly demonstrates that UFW was actively filtering traffic on the server.

📂 **Evidence:** [`nmap_before_ufw.txt`](stage3/nmap_before_ufw.txt), [`nmap_after_ufw.txt`](stage3/nmap_after_ufw.txt)

### 3.9 Docker and Firewall Considerations

Docker publishes container ports through its own iptables NAT and forwarding rules, so traffic to published ports may not be handled by the normal UFW INPUT rules. The `DOCKER-USER` chain lets administrators filter forwarded Docker traffic before Docker's own forwarding rules are evaluated.

The service snapshot showed a DVWA container in an exited state, with no active published port mapping.

This behaviour is an important consideration when securing Linux servers that run Docker containers.

### 3.10 Investigation of TCP Port 587

Nmap repeatedly reported TCP port 587 as open, but no local listening process was found.

#### Investigation Steps

**1. Local listening services**

```bash
sudo ss -lntp
```

No service was listening on TCP port 587.

**2. Docker containers and port mappings**

```bash
sudo docker ps --format "table {{.Names}}\t{{.Ports}}"
```

No running container or published mapping explaining port 587 was identified. The stopped DVWA container showed no port 587 mapping.

**3. iptables NAT rules**

```bash
sudo iptables -t nat -L -n -v
```

Docker-related NAT configuration was present, with no visible port-specific rule for 587.

**4. Azure NSG**: No explicit inbound allow rule for TCP port 587 was identified.

**5. Public IP and Load Balancer**: The public IP belonged to the virtual machine, and no associated Load Balancer explained the result.

**6. Packet capture on the server**: tcpdump was run during external scans. No matching packet details were displayed on the primary interface during the observed test windows.

**7. Additional external tests**

- From a separate client network (phone hotspot), Nmap still reported port 587 as open.
- A scan against an unrelated host did not show the same result.
- The Kali capture recorded SYN packets sent to the Azure public IP and SYN-ACK responses from that address. This confirms responses were received, but not which component generated them.

#### Findings

| Investigation area | Finding |
|---|---|
| External Nmap scan | Port 587 repeatedly reported open |
| Separate client network | Port 587 also reported open |
| Local listening services | No listener identified |
| Docker | No relevant running container or published mapping |
| iptables NAT | No visible port-specific forwarding rule |
| Azure NSG | No explicit inbound allow rule |
| Load Balancer | None associated |
| Packet capture | Source of the response not established |

#### Conclusion

The source of the externally observed response **remains unidentified**. This is documented as an unresolved network observation, not as confirmation of a running SMTP service or proof of a specific vulnerability.

### 3.11 Running Services and Information Disclosure

A later snapshot was collected on **December 8, 2026, at 04:42 UTC**:

- OpenSSH listening on TCP port 22.
- Apache listening on TCP port 80.
- XRDP listening on TCP port 3389.
- CUPS bound to localhost on TCP port 631.
- Docker and containerd running.
- A DVWA container in an exited state.
- No local TCP listener on port 587.

The SSH banner exchange also disclosed the OpenSSH version, which can help an observer identify software for further investigation.

**Possible mitigations:**

- Keep exposed services and operating system packages updated.
- Disable unnecessary services.
- Restrict management services to trusted source addresses.
- Avoid unnecessary service banner exposure where supported.
- Review firewall and cloud network security rules regularly.
- Monitor unexpected external port responses.

> The version information is service identification evidence, not proof that the software is vulnerable.

📂 **Evidence:** [`running_services_updated.txt`](stage3/running_services_updated.txt)

### 3.12 Outcome

This stage established a default-deny inbound policy, retained outbound connectivity, applied SSH rate limiting and used Azure network restrictions as an additional layer. The namespace test demonstrated the effect of UFW rules, and the port 587 discrepancy was documented as unresolved.

📂 **Evidence:** [`stage3/`](stage3/)

---

## 📁 Repository Structure

```text
Bincom-Network-Security-Lab/
│
├── screenshots/
│
├── stage1/
│   ├── detailed_enumeration.txt
│   ├── full_tcp_scan.txt
│   ├── os_detection.txt
│   └── service_version_scan.txt
│
├── stage2/
│   ├── azure_traffic.pcap
│   └── post_hardening_scan.txt
│
├── stage3/
│   ├── http-auth-lab/
│   │   ├── http_plaintext.pcap
│   │   ├── http_plaintext_payload.txt
│   │   ├── http_plaintext_tcpdump.txt
│   │   ├── https_encrypted.pcap
│   │   ├── https_encrypted_payload.txt
│   │   └── https_encrypted_tcpdump.txt
│   │
│   ├── evidence_notes.md
│   ├── harden_ufw.sh
│   ├── nmap_after_ufw.txt
│   ├── nmap_before_ufw.txt
│   ├── port587_hotspot_test.txt
│   ├── port587_kali_capture.pcap
│   ├── port587_kali_capture_summary.txt
│   ├── port587_unrelated_host_test.txt
│   ├── running_services_updated.txt
│   ├── service_version_scan.txt
│   ├── ssh_rate_limit_evidence.txt
│   ├── targeted_scan_after_hardening.txt
│   ├── targeted_scan_before_hardening.txt
│   ├── ufw_after_hardening.txt
│   ├── ufw_before_hardening.txt
│   └── ufw_evidence_notes.md
│
├── NETWORK SECURITY ONBOARDING REPORT.pdf
└── README.md
```

---

## 🏁 Conclusion

The assessment covered network reconnaissance, packet analysis, firewall hardening and security validation on an Azure Ubuntu server.

UFW was configured with a default-deny inbound policy and SSH rate limiting, and Azure network security restrictions were reviewed. A network namespace test demonstrated the effect of firewall rules on port accessibility. The packet captures showed the difference between plaintext HTTP and encrypted HTTPS, and the TCP port 587 result remains an unresolved external observation.

---
