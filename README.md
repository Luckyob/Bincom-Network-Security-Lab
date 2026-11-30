# 🛡️ Network Security Fundamentals: Port Scanning, Packet Capture and Host Firewall Hardening

## 📌 Project Overview

This project documents a controlled and authorized network security assessment carried out as part of the Bincom Cybersecurity Internship onboarding activities.

The assessment focused on network reconnaissance, service enumeration, packet capture and protocol analysis, host-based firewall configuration, and security validation on an Azure-hosted Ubuntu server.

The practical work was performed using Kali Linux as the testing workstation and an Azure-hosted Ubuntu Server 24.04.5 LTS as the target environment.

### 🎯 Objectives

- 🔍 Identify exposed network ports and running services.
- 🗺️ Perform network reconnaissance and service enumeration using Nmap.
- 📦 Capture and analyse network traffic using tcpdump and Wireshark.
- 🔓 Examine the differences between plaintext HTTP and encrypted HTTPS traffic.
- 🧱 Configure and verify UFW on the Azure Ubuntu server.
- 🔐 Implement SSH rate limiting and restrict SSH access through Azure Network Security Groups.
- 🧪 Validate firewall behaviour using a controlled network namespace.
- 🕵️ Investigate an externally reported open TCP port 587.
- 📝 Document findings, configurations, test results and supporting evidence.

## 🧪 Assessment Environment

| Component | Details |
|---|---|
| 💻 Testing workstation | Kali Linux |
| ☁️ Target environment | Azure Virtual Machine |
| 🐧 Target operating system | Ubuntu Server 24.04.5 LTS |
| 🗺️ Network scanning | Nmap |
| 📦 Packet capture | tcpdump |
| 🦈 Packet analysis | Wireshark 4.6.6 |
| 🧱 Host firewall | UFW |
| 🛡️ Network security | Azure Network Security Group (NSG) |
| 🧰 Additional tools | Docker CLI, iptables, curl |
| ✅ Assessment type | Controlled and authorized lab assessment |

---

# 🔍 Stage 1: Network Reconnaissance and Service Enumeration

## 🎯 1.1 Objective

The first stage involved identifying externally visible network services and determining which TCP ports were accessible on the Azure-hosted Ubuntu server.

Nmap was used to perform TCP port scanning, service detection and operating system identification.

## 🗺️ 1.2 Network Scanning

The following scans were performed:

**Full TCP SYN scan**

```bash
sudo nmap -sS -Pn -p- <TARGET_IP>
```

**Service and version detection**

```bash
sudo nmap -sV -sC -Pn <TARGET_IP>
```

**Operating system detection**

```bash
sudo nmap -O -Pn <TARGET_IP>
```

**Aggressive scan**

```bash
sudo nmap -A -Pn <TARGET_IP>
```

The scan results were saved as text files for documentation and verification.

## 🔑 1.3 Reconnaissance Findings

The full TCP scan identified two externally reported open ports:

| Port | Service Label | Observation |
|---|---|---|
| 22/tcp | 🔐 SSH | 🟢 Open |
| 587/tcp | 📧 Submission | 🟢 Reported open by Nmap |

Port 22 was identified as SSH, running OpenSSH 9.6p1 Ubuntu 3ubuntu13.20.

Port 587 was labelled `submission` by Nmap. However, further service identification attempts could not establish an SMTP connection or confirm a running SMTP service.

The full TCP scan also reported 65,533 filtered ports.

## ✅ 1.4 Server-Side Service Verification

The server's local listening services were checked using:

```bash
sudo ss -lntp
```

The command identified local listeners associated with:

- 🔐 SSH on TCP port 22.
- 🌍 Apache HTTP on TCP port 80.
- 🖥️ XRDP on TCP port 3389.

No local listener was identified on TCP port 587. 🚫

This comparison was important because an externally reported open port does not automatically establish that a corresponding application is listening locally on the server.

## 🏁 1.5 Stage 1 Outcome

The reconnaissance stage established the externally visible port information and identified services listening locally on the Ubuntu server.

The results also provided a baseline for the subsequent packet capture, firewall configuration and network investigation stages.

**📂 Evidence:** `stage1/`

---

# 📡 Stage 2: Packet Capture and Protocol Analysis

## 🎯 2.1 Objective

The second stage focused on capturing and analysing network traffic to understand TCP communication, SSH session establishment and the security differences between plaintext HTTP and encrypted HTTPS traffic.

The assessment used tcpdump to capture packets and Wireshark to inspect the resulting PCAP files.

## 🔐 2.2 SSH Traffic Capture

SSH traffic between the testing workstation and the Azure Ubuntu server was captured using:

```bash
sudo tcpdump -i any -nn 'host <TARGET_IP> and (tcp port 22 or tcp port 587)' -w azure_traffic.pcap
```

The resulting capture was opened in Wireshark.

The display filter used for SSH analysis was:

```text
tcp.port == 22
```

The packet capture contained 109 packets and four SSH sessions.

The analysis identified:

- 🤝 TCP three-way handshake activity.
- 🏷️ SSH version exchange.
- 🔑 SSH key exchange activity.
- 🔒 Encrypted SSH traffic.
- 📨 TCP acknowledgements and retransmissions.
- 🔚 Connection termination using FIN/ACK packets.

The SSH version banners identified OpenSSH 10.3p1 Debian-5 on the Kali testing workstation and OpenSSH 9.6p1 Ubuntu-3ubuntu13.20 on the Ubuntu server.

The capture demonstrated the establishment and communication of SSH sessions, including the transition to encrypted SSH traffic.

## 🔓 2.3 HTTP Plaintext Authentication Test

A controlled local HTTP authentication test was conducted to demonstrate the exposure of application data transmitted without transport encryption.

A temporary HTTP service was hosted on:

```text
127.0.0.1:8081
```

A simulated login request was submitted while tcpdump captured the traffic.

The resulting capture was saved as:

```text
http_plaintext.pcap
```

The capture was examined in Wireshark using:

```text
http
```

The analysis demonstrated that HTTP form data, including the simulated login values, could be inspected in readable plaintext.

This illustrated the security risk associated with transmitting authentication information over unencrypted HTTP connections. ⚠️

## 🔒 2.4 HTTPS Encrypted Authentication Test

A corresponding HTTPS authentication test was conducted using a temporary local HTTPS service on:

```text
127.0.0.1:8443
```

A self-signed certificate was used for the controlled test environment.

A simulated login request was submitted while the traffic was captured.

The resulting capture was saved as:

```text
https_encrypted.pcap
```

The capture was examined in Wireshark to identify TLS communication and encrypted application traffic.

Unlike the HTTP test, the application data was not displayed as readable plaintext in the packet capture.

## ⚖️ 2.5 HTTP and HTTPS Comparison

| Feature | 🔓 HTTP | 🔒 HTTPS |
|---|---|---|
| Transport protection | No TLS encryption | TLS encryption |
| Application data visibility | Readable in plaintext | Encrypted application data |
| Authentication data exposure | Can be exposed during transmission | Protected by TLS when correctly configured |
| Default port | 80 | 443 |
| Security | Not suitable for transmitting sensitive information without additional protection | Provides encrypted transport |

The two controlled tests demonstrated why HTTPS should be used when transmitting authentication information and other sensitive application data.

## 🏁 2.6 Stage 2 Outcome

The packet capture and protocol analysis stage demonstrated TCP communication, SSH session establishment and the difference between plaintext HTTP traffic and encrypted HTTPS traffic.

The PCAP files were retained in the repository as supporting evidence.

**📂 Evidence:** `stage2/` and `stage3/http-auth-lab/`

---

# 🔥 Stage 3: Host-Based Firewall Hardening, Validation and Network Investigation

## 🎯 3.1 Objective

The third stage focused on securing the Azure Ubuntu server through host-based firewall configuration, SSH protection, Azure network access restrictions and controlled firewall validation.

Additional investigation was performed to understand the externally reported open TCP port 587.

## 🧱 3.2 Initial Firewall Assessment

The initial UFW status was checked on the Azure Ubuntu server using:

```bash
sudo ufw status verbose
```

The firewall was initially inactive.

The server's hostname, date and firewall status were also checked to establish that the configuration and verification were performed on the intended Azure Ubuntu environment.

## 🛠️ 3.3 UFW Firewall Configuration

UFW was configured to apply a default-deny inbound policy while permitting outgoing connections.

The following commands were used:

```bash
# Set default incoming policy
sudo ufw default deny incoming

# Set default outgoing policy
sudo ufw default allow outgoing

# Configure SSH rate limiting
sudo ufw limit 22/tcp

# Enable the firewall
sudo ufw enable
```

The earlier unrestricted HTTP allowance and duplicate SSH allowance were removed during configuration review. 🧹

The final configuration retained SSH rate limiting rather than maintaining a separate unrestricted TCP port 22 allowance.

## ⏱️ 3.4 SSH Rate Limiting

SSH rate limiting was configured to reduce the risk of repeated connection attempts and automated brute-force activity against the remote administration service.

The command used was:

```bash
sudo ufw limit 22/tcp
```

This applies UFW's rate-limiting action to incoming SSH connections on TCP port 22.

The configuration was verified using:

```bash
sudo ufw status verbose
```

The numbered firewall rules were also inspected using:

```bash
sudo ufw status numbered
```

The SSH rule was checked for the `LIMIT` action rather than a general `ALLOW` action.

Where IPv4 and IPv6 rules are enabled, the corresponding entries should reflect the configured rate-limiting policy.

## ☁️ 3.5 Azure Network Security Group SSH Restriction

In addition to the host-based UFW configuration, the Azure Network Security Group (NSG) was updated to restrict inbound SSH access.

The inbound SSH security rule was restricted to the administrator's authorized public IP address rather than allowing SSH connections from any internet source.

This provides an additional network-level access control layer before traffic reaches the virtual machine.

The two controls serve complementary purposes:

- **☁️ Azure NSG restriction:** Limits the source IP addresses permitted to access SSH.
- **⏱️ UFW rate limiting:** Limits repeated SSH connection attempts at the host firewall level.

Together, these measures provide layered protection for remote SSH administration. 🔐
<img width="1366" height="728" alt="image" src="https://github.com/user-attachments/assets/5d2ff9b6-ef65-420b-8de2-45e8951c95e4" />


## 📋 3.6 Final Firewall Policy

The final UFW configuration follows these policies:

| Traffic or Service | Final Policy |
|---|---|
| ⬇️ Incoming connections | 🚫 Denied by default |
| ⬆️ Outgoing connections | ✅ Allowed by default |
| 🔐 SSH (TCP 22) | ⏱️ Rate limited |
| 🌍 HTTP (TCP 80) | 🚫 No inbound UFW allowance |
| 🖥️ XRDP (TCP 3389) | 🚫 No inbound UFW allowance |
| 🌐 Other unsolicited inbound traffic | 🚫 Denied by default |

Although Apache and XRDP were identified as listening services locally, their presence as local listeners does not automatically mean that external connections are permitted.

The firewall policy determines whether unsolicited inbound traffic is allowed through UFW.

## 🧪 3.7 Firewall Validation Using a Network Namespace

The initial external Nmap scans did not clearly demonstrate the effect of the UFW changes because external network filtering could influence the scan results.

To provide a controlled validation of the host firewall, a temporary network namespace was created on the Azure Ubuntu server.

The test used:

| Component | Address |
|---|---|
| 🖧 Host-side virtual interface | 10.10.10.1/24 |
| 🔍 Scanner namespace interface | 10.10.10.2/24 |
| 🎯 Test service | TCP port 8000 |

Connectivity between the host and scanner namespace was verified before testing.

A temporary TCP service was then made available on port 8000.

**✅ Test 1: Firewall Allow Rule Active**

A temporary UFW rule was added:

```bash
sudo ufw allow from 10.10.10.2 to any port 8000 proto tcp
```

A scan was performed from the scanner namespace.

The result identified TCP port 8000 as open.

**🚫 Test 2: Firewall Allow Rule Removed**

The temporary allow rule was removed.

The same Nmap scan was performed again from the scanner namespace.

This time, TCP port 8000 was reported as filtered.

## 📊 3.8 Firewall Validation Results

| Test Condition | Nmap Result |
|---|---|
| ✅ Temporary UFW allow rule active | 🟢 Port 8000 open |
| 🚫 Temporary UFW allow rule removed | 🟡 Port 8000 filtered |

This controlled test demonstrated that changing the host firewall rule directly affected the accessibility of the test service.

The results provide evidence that UFW was actively filtering traffic on the Azure Ubuntu server.

**📂 Supporting evidence:**
- `nmap_before_ufw.txt`
- `nmap_after_ufw.txt`

## 🐳 3.9 Docker and Firewall Considerations

Docker can publish container ports through its own iptables NAT and forwarding rules.

Depending on the configuration, traffic directed to published Docker container ports may not be handled by the normal UFW INPUT rules in the same way as traffic directed to host services.

The `DOCKER-USER` chain provides a location for administrators to apply custom filtering rules to forwarded Docker traffic before Docker's subsequent forwarding rules are evaluated.

This is an important consideration when securing Linux servers that run Docker containers because UFW rules alone may not provide complete control over all published container ports. ⚠️

Docker-related networking and firewall behaviour were considered during the assessment's service and port investigation.

## 🕵️ 3.10 Investigation of TCP Port 587

During external reconnaissance, Nmap repeatedly reported TCP port 587 as open.

However, local service verification did not identify a listening process on that port.

A further investigation was conducted to understand the discrepancy.

### 🔎 Investigation Steps

**1. 🔌 Local listening service verification**

```bash
sudo ss -lntp
```

The output did not identify a local service listening on TCP port 587.

**2. 🐳 Docker container and port mapping inspection**

```bash
sudo docker ps --format "table {{.Names}}\t{{.Ports}}"
```

No running Docker container or published container port mapping explaining TCP port 587 was identified.

**3. 🔀 iptables NAT inspection**

```bash
sudo iptables -t nat -L -n -v
```

The inspection identified Docker-related NAT configuration but did not reveal a visible port-specific forwarding rule explaining TCP port 587.

**4. ☁️ Azure NSG inspection**

The Azure NSG inbound rules were reviewed.

The rules included:
- An SSH inbound rule for TCP port 22.
- The default Azure virtual network inbound rule.
- The Azure Load Balancer inbound rule.
- The default deny-all inbound rule.

No explicit inbound NSG allow rule for TCP port 587 was identified.

**5. ⚖️ Public IP and Load Balancer association review**

The public IP association was checked and confirmed to belong to the virtual machine.

No Load Balancer association was identified that explained the external port 587 result.

**6. 📦 Network packet capture**

Traffic involving TCP port 587 was monitored using tcpdump.

The following commands were used during the investigation:

```bash
sudo tcpdump -ni any -s 0 -w ~/port587_investigation.pcap 'tcp port 587'
```

A focused capture was also performed on the primary network interface:

```bash
sudo tcpdump -ni eth0 -vvv 'tcp port 587'
```

External Nmap scans were initiated during the observation periods.

The packet capture did not establish the source of the externally observed TCP 587 response. No matching packet details were displayed on the primary interface during the observed test windows.

### 📊 Port 587 Investigation Findings

| Investigation Area | Finding |
|---|---|
| 🗺️ External Nmap scan | TCP port 587 repeatedly reported open |
| 🔌 Local listening services | No listener identified |
| 🐳 Docker containers | No relevant running container or published port mapping identified |
| 🔀 iptables NAT | No visible port-specific forwarding rule identified |
| ☁️ Azure NSG | No explicit inbound allow rule for port 587 identified |
| ⚖️ Load Balancer | No associated Load Balancer identified |
| 📦 Packet capture | Source of the external response not established |

### ❓ Investigation Conclusion

The investigation identified a discrepancy between the external Nmap results and the services and network configuration visible on the Ubuntu server.

Although external scans repeatedly reported TCP port 587 as open, the investigation did not identify a corresponding local listener, Docker port mapping, visible port-specific NAT rule or explicit Azure NSG allow rule.

The source of the externally observed response therefore remains unidentified.

The finding is documented as an unresolved network observation. It is not treated as confirmation that an SMTP service is running on the server or as proof of a specific vulnerability.

---

# 📁 Repository Structure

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
│   └── post-hardening_scan.txt
│
├── stage3/
│   ├── http-auth-lab/
│   │   ├── http_plaintext.pcap
│   │   └── https_encrypted.pcap
│   │
│   ├── evidence_notes.md
│   ├── harden_ufw.sh
│   ├── nmap_after_ufw.txt
│   ├── nmap_before_ufw.txt
│   ├── service_version_scan.txt
│   └── ssh_rate_limit_evidence.txt
│
├── NETWORK SECURITY ONBOARDING REPORT.pdf
├── README.md
└── Running services
```

# 🏁 Conclusion

The assessment covered network reconnaissance, packet analysis, firewall hardening and security validation on an Azure Ubuntu server. UFW was configured, SSH protections were implemented, and firewall behaviour was validated through controlled testing. The findings and supporting evidence are documented in this repository.
