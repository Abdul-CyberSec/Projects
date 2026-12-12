# Cyber Threat and Cloud Resilience in the Age of AI

> This post draws on two NCSC sources: *[The impact of AI on cyber threat from now to 2027](https://www.ncsc.gov.uk/report/impact-ai-cyber-threat-now-2027)* and the *[NCSC cloud security collection](https://www.ncsc.gov.uk/collection/cloud)*.

## What this post covers

1. Where the cyber threat is heading from 2026, especially with AI.
2. How to read recent cloud outages through a resilience and security lens.

Two ideas run through it:

- AI is expected to amplify existing threats.
- Cloud dependency means a reliability problem can cascade well beyond one service or region.

## AI as a catalyst for cybercrime

The NCSC's assessment looks at how AI developments may affect the cyber threat between now and 2027. The practical reading for a defender:

- AI can increase the scale and efficiency of intrusion steps: social engineering, vulnerability research, exploitation workflows and malware development.
- That puts more pressure on the basics: patching, hardening, detection and response speed.

## What cloud outages reveal about resilience

Outages often expose hidden dependencies that resilience plans ignore: DNS, control planes, automation and chains of provider dependencies.

### Example: AWS US-EAST-1, 20 October 2025

Per a [third-party write-up](https://medium.com/@ismailkovvuru/aws-us-east-1-dns-dynamodb-outage-oct-20-2025-root-cause-lessons-and-the-future-of-cloud-47bd1848a0c8), the outage involved a DNS problem that stopped applications resolving the correct address for the DynamoDB API, which disrupted many online services. *(To do: replace this with AWS's own post-event summary or another primary source.)*

**Lesson for cloud customers:** a multi-region design is not enough if the architecture still depends on a central component, such as DNS resolution or a single region's control plane.

## Connecting the two trends

The trends reinforce each other:

- **AI pressure** means faster, more scalable attacks and less time between a vulnerability becoming known and being exploited, so defenders must cut delays.
- **Cloud dependency** means outages and control-plane failures can slow a defender's ability to deploy mitigations or recover.

Resilience is therefore a security capability: patch fast, detect early, recover reliably, and repeat at scale.

## Good practice

The NCSC Cloud Security Principles make a useful backbone. They cover data protection, asset protection and resilience, separation, governance, operational security, identity, audit and secure use.

### A. Shrink the exploit window

- Keep an asset inventory and a view of exposure, starting with internet-facing systems.
- Define patch SLAs and track compliance.
- Scan continuously and prioritise findings, rather than scanning occasionally and reacting in a panic.

### B. Design for provider disruption

- Map dependencies: DNS, identity, control plane, regions and third-party SaaS.
- Decide what must fail over and what can degrade gracefully.
- Keep a provider-outage runbook as well as security-incident runbooks.

### C. Treat control-plane access as critical

- Define break-glass access procedures.
- Provide alternative deployment paths where feasible.
- Practise deploying under a partial outage with game days.

### D. Make observability a resilience control

- Centralise logs, and protect them.
- Monitor authentication, token use, configuration changes and control-plane events.
- Test that investigation still works when systems are degraded.

### E. Build a learning loop

Treat each outage as input to a structured improvement cycle:

- Capture timelines.
- Run your own post-incident reviews, even if the provider publishes one.
- Track remediation actions to completion.

## Takeaway

Assume that attackers will move faster and that your providers will occasionally fail. Resilient organisations plan for both and rehearse the response before they need it.
