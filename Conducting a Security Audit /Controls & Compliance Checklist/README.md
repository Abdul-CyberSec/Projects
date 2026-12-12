# Controls and Compliance Checklist

Botium Toys is a fictional company. Each item answers one question: does the company currently have this control, or follow this best practice?

## Controls assessment

| Control | In place? |
| --- | :---: |
| Least privilege | ❌ No |
| Disaster recovery plans | ❌ No |
| Password policies | ❌ No |
| Separation of duties | ❌ No |
| Firewall | ✅ Yes |
| Intrusion detection system (IDS) | ❌ No |
| Backups | ❌ No |
| Antivirus software | ✅ Yes |
| Manual monitoring, maintenance and intervention for legacy systems | ❌ No |
| Encryption | ❌ No |
| Password management system | ❌ No |
| Locks (offices, storefront, warehouse) | ✅ Yes |
| Closed-circuit television (CCTV) | ✅ Yes |
| Fire detection and prevention (alarm, sprinklers, etc.) | ✅ Yes |

A password policy exists, but it is weak and below current minimum complexity requirements, so it is marked "No". See the [risk assessment](../Risk%20Assesment).

## Compliance assessment

### Payment Card Industry Data Security Standard (PCI DSS)

| Best practice | Followed? |
| --- | :---: |
| Only authorised users have access to customers' credit card information | ❌ No |
| Card information is stored, accepted, processed and transmitted in a secure environment | ❌ No |
| Data encryption is used to protect card transaction touchpoints and data | ❌ No |
| Secure password management policies are adopted | ❌ No |

### General Data Protection Regulation (GDPR)

| Best practice | Followed? |
| --- | :---: |
| E.U. customers' data is kept private and secure | ❌ No |
| A plan exists to notify E.U. customers within 72 hours of a breach | ✅ Yes |
| Data is properly classified and inventoried | ❌ No |
| Privacy policies, procedures and processes are enforced to document and maintain data | ✅ Yes |

### System and Organization Controls (SOC 1 and SOC 2)

| Best practice | Followed? |
| --- | :---: |
| User access policies are established | ❌ No |
| Sensitive data (PII/SPII) is confidential and private | ❌ No |
| Data integrity ensures data is consistent, complete, accurate and validated | ✅ Yes |
| Data is available to authorised individuals | ✅ Yes |

## Recommendations

To strengthen its security posture, the IT manager should implement the missing controls, in this order of urgency:

1. **Protect cardholder data and PII/SPII.** Encrypt it, and restrict access with least privilege and separation of duties. This addresses the highest compliance and breach risk.
2. **Fix authentication.** Strengthen the password policy to meet current complexity requirements and adopt a centralised password management system to enforce it.
3. **Prepare for incidents.** Write a disaster recovery plan and take regular backups of critical data.
4. **Improve detection.** Deploy an IDS/IPS to identify and respond to suspicious network activity.
5. **Manage legacy systems.** Set a regular schedule for monitoring and patching them, with clear intervention steps.
6. **Know the data.** Classify and inventory assets and data, which also supports GDPR compliance.
