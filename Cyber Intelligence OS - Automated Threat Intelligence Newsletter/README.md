# Cyber Intelligence OS: an automated threat intelligence newsletter

Cyber Intelligence OS is my own security news service. Every few hours it reads about 170 trusted sources, removes duplicates, ranks what matters, and gives me a short daily brief and a weekly newsletter, by email and on a private dashboard on my phone.

It runs in the cloud by itself for well under £10 a month.

> **In one sentence for non-technical readers:** it works like a newspaper editor who never sleeps. It reads everything, throws away repeats, checks the facts, and puts the most important security stories on the front page.

The code is in a private repository. I can show it on request.

![The home page](images/02-home.png)

---

### Why I built it

Keeping up with cyber security means following government agencies, police, vendors, researchers and news sites. Hundreds of articles a day, often ten articles about the same attack. I wanted:

- one place to read the important news in five minutes each morning
- stories ranked by real risk, not by how loud the headline is
- UK and European news first, then the US and the rest of the world
- vulnerabilities ordered by whether attackers are **actually exploiting them**, not only by severity score
- free training, certification discounts, events and jobs, checked against their official pages

### Scope of the project

- **Collection:** about 170 sources: the NCSC, CISA, Europol and other agencies, police, threat intelligence teams (SANS ISC, Microsoft, Cisco Talos, CrowdStrike, Elastic, Red Canary), vendor advisories, news sites, podcasts and research. Plus general AI news (AI labs, the UK AI Security Institute, the AI sections of news sites) in a separate section.
- **Vulnerability data:** the CISA Known Exploited Vulnerabilities list, NVD, FIRST EPSS (the likelihood of exploitation) and GitHub advisories.
- **Processing:** cleaning, language detection, duplicate detection, grouping articles about the same event into one story, categories, and a risk score with the reasons shown.
- **Publishing:** a daily brief, a weekly newsletter, urgent alerts, a dashboard that installs on a phone (PWA), and email.
- **Optional AI analysis**, off by default, with a hard monthly spending cap.

### Learning objectives

- Collect threat intelligence at scale, legally and politely: respect robots.txt and rate limits, and store links and short extracts instead of copying articles.
- Prioritise risk the way a SOC analyst does, so that not every alert matters equally.
- Design a system that is secure from the start: least privilege, secrets management, authentication, protection against malicious content.
- Run real infrastructure in the cloud cheaply and reliably.
- Explain technical work in plain language.

---

## How it works

```mermaid
flowchart LR
    A[~170 sources<br/>agencies, vendors, news,<br/>vulnerability feeds] --> B[Collect<br/>every 3 hours]
    B --> C[Clean and check<br/>untrusted content]
    C --> D[Remove duplicates<br/>group into stories]
    D --> E[Categorise and<br/>score the risk]
    E --> F[(Database)]
    F --> G[Daily brief<br/>and weekly newsletter]
    F --> H[Private dashboard<br/>on phone and computer]
    G --> I[Email]
```

| Part | Technology |
|---|---|
| Pipeline (collect, analyse, score, publish) | Python, run on a schedule by GitHub Actions |
| Database | Cloudflare D1 (SQLite) in the cloud, SQLite on my computer |
| Dashboard | React, TypeScript, Tailwind, installable as a phone app (PWA), hosted on Cloudflare Pages |
| Email | Resend |
| Optional AI | Anthropic Claude, behind a provider switch and a monthly budget cap |
| Tests | About 350 automated tests (pytest), browser tests (Playwright) on phone and desktop sizes |

### How a story is ranked

Every story gets a score out of 100, and the dashboard shows why. The score is built from:

- **Severity** and whether the flaw is **being exploited** (confirmed by an official source, reported by the news, or only a proof of concept)
- **Scale:** how many people or organisations are affected
- **Where:** the UK first, then Europe, the US and global
- **Critical infrastructure** and **financial damage**
- **Source reliability:** official sources rate highest, and several independent sources raise confidence
- **Recency**

The system **never says a flaw is "exploited in the wild" without evidence.** It also reads "there is no evidence this was exploited" correctly as *no* evidence.

![A story with its score explained](images/04b-story-score.png)

Each story also says why it matters and what to do, and quotes what each source reported, marking claims that aren't confirmed.

![A story](images/04-story.png)

---

## Screenshots

### Daily brief
Urgent threats first, then top stories, then the UK, Europe, the US and global, then critical vulnerabilities, AI news and opportunities.

![Daily brief](images/03-daily-brief.png)

### Vulnerabilities ordered by real-world risk
Known exploitation first, with the EPSS probability and the CISA deadline, not only the CVSS score.

![Vulnerabilities](images/05-vulnerabilities.png)

### Threat feed
![Threats](images/06-threats.png)

### Weekly newsletter
![Weekly newsletter](images/10-weekly.png)

### Events, training and certification offers
Each offer is checked against its official page. Nothing is invented: an offer that can't be confirmed is marked as such.

![Events](images/07-events.png)

### Source health
Every source is monitored. A failing source is retried and reported, never silently ignored.

![Sources](images/08-sources.png)

### Settings
Everything can be changed without touching code: regions, topics, publishing times, AI on or off, and the monthly budget.

![Settings](images/09-settings.png)

### On my phone
<p>
<img src="images/11-phone-home.png" width="300" alt="Home page on a phone">
<img src="images/12-phone-daily.png" width="300" alt="Daily brief on a phone">
</p>

### The emails
<p>
<img src="images/13-email-daily.png" width="420" alt="Daily brief email">
<img src="images/14-email-weekly.png" width="420" alt="Weekly newsletter email">
</p>

### Explaining it to non-technical people
The dashboard has an *About this project* page: the plain-language explanation I use in interviews.

![About this project](images/15-about.png)

### Private by design
The dashboard is locked. Without the access key, it shows only this page.

![Sign in](images/01-sign-in.png)

---

## Security decisions

| Risk | What I did |
|---|---|
| Someone finds the dashboard | It needs an access key. The server stores only a **one-way hash** of the key, so even a stolen database can't be used to sign in. Sessions use secure, HttpOnly, SameSite=Strict cookies, and sign-in attempts are rate limited. |
| Stolen API tokens | **Least privilege:** each token can do only its own job. The collector can write to the database but can't change the website, and the publisher can't read email. Secrets live in GitHub's encrypted secrets, never in the code. |
| Malicious articles | All collected content is treated as **untrusted**. HTML is sanitised, links are checked (no internal network addresses, no unsafe schemes), and downloaded files or scripts are never run. |
| Prompt injection | When AI is on, article text is clearly marked as data, and the AI is told never to follow instructions inside it. Its answers are checked against the source text before use. |
| Website attacks | A strict Content Security Policy, no third-party scripts, the site can't be embedded in other sites (clickjacking), and HTTPS everywhere. |
| Unexpected bills | AI is off by default, with a hard monthly cap. When the cap is reached, AI stops and everything else carries on. No automatic upgrades to paid plans. |
| Losing data | Scheduled, compressed backups, checked by reading them back. |
| Copyright and terms of use | It respects robots.txt and rate limits, doesn't get around paywalls or logins, and stores links with short extracts, not whole articles. |

---

## Challenges and what I learned

- **Duplicate stories:** the same attack is reported by many outlets with different headlines. I combined word similarity, shared CVE numbers and time windows. When two separate story groups turn out to be the same event, they are merged, and old links still work.
- **"Exploited" is a strong claim:** many articles say "there is no evidence of exploitation". I had to make sure negative sentences are never read as evidence.
- **Deployment:** my first cloud deployment failed because an API token had been copied wrongly. Reading the error log ("Invalid format for Authorization header") showed exactly which secret was wrong. Good logs and clear error messages save hours.
- **Cost control:** the cloud database has free limits, so the pipeline avoids needless writes. A repeat run with no news makes zero writes.
- **Explaining it simply:** writing the setup guides for a non-technical reader made me understand every part better.

### Skills demonstrated

Threat intelligence collection · vulnerability prioritisation (CVSS, EPSS, CISA KEV) · risk scoring · secure design (least privilege, secrets management, authentication, input validation, CSP) · Python · SQL · TypeScript and React · cloud deployment (Cloudflare, GitHub Actions) · automated testing · technical writing.

### How I built it

I designed, tested and deployed the system with **Claude Code**, an AI coding assistant, as a pair programmer. I decided what it should do and how it should be secured, reviewed the results, ran the tests, and set up and operate the cloud services myself. Using AI tools safely and checking their output is part of the skill set, and it's why the project treats AI as optional, budgeted and untrusted.

### Status

- **Built and tested:** collection, analysis, scoring, editions, dashboard, email, backups.
- **Running in the cloud since December 2026:** about 170 sources, collected every 3 hours with no failures.
- **Next:** a sysadmin and patching section (Patch Tuesday, Linux security notices), and a Gmail newsletter reader (built, not yet switched on).
