# What Is Data Masking and How Does It Work?

Data breaches are becoming more common, and protecting sensitive information matters more every year. Data masking is one way to reduce that risk. This post explains what it is, how it works, and where it fits.

## What data masking is

Data masking creates a disguised version of sensitive data. The real values are replaced with fake but realistic ones that keep the same structure and remain usable, without exposing anything confidential. Organisations can then use the masked copy for testing, training and development without putting real customer data at risk.

Masking is more than scrambling values at random. Good masking follows these principles:

1. **Irreversibility.** It should not be possible to recover the original values from the masked data.
2. **Accuracy.** Masked data should stay meaningful enough for testing or analytics.
3. **Referential integrity.** If datasets are linked (for example, a customer ID appearing in several tables), masking must treat the value the same way everywhere so the links still work.
4. **Selective masking.** Only sensitive fields need masking.
5. **Repeatability.** Running the same process again should give consistent results.

## Types of data masking

No single approach fits every situation.

| Type | How it works | Typical use |
| --- | --- | --- |
| **Static** (SDM) | Alters sensitive values in a copy or backup of a database, keeping its structure | Sharing a dataset for development or testing |
| **Dynamic** (DDM) | Masks data in real time as it is accessed | Stopping unauthorised users from seeing sensitive values |
| **On-the-fly** | Masks data while it moves between systems | Migrations and data pipelines |
| **Deterministic** | The same input always produces the same masked output | Keeping values consistent across datasets |
| **Statistical obfuscation** | Changes data while preserving its statistical properties | Analytics without exposing real records |

## Common techniques

- **Substitution** replaces real values with realistic random ones, such as swapping real names for names from a fake dataset.
- **Shuffling** rearranges existing values within a column, so the values remain but no longer belong to the right records.
- **Variance** shifts numeric values by a small amount, such as changing birth dates by up to 60 days.
- **Encryption** encodes data so it is unreadable without a key. Unlike the other techniques it is reversible, so it protects data but does not satisfy the irreversibility principle on its own.
- **Nulling out or deletion** removes the sensitive value altogether.

## How masking reduces the impact of a breach

If an attacker reaches a masked dataset, such as a test or development database, what they get is worthless, because the real values are not there. This is why masking non-production copies of data is a common safeguard: those environments usually have weaker access controls than production.

Masking complements other controls rather than replacing them. It does not protect the live production database, which still needs access control, encryption and monitoring.

## Masking and compliance

Regulations and standards expect organisations to protect personal and payment data. Masking supports several of them:

- **GDPR** requires appropriate technical measures to protect personal data and encourages data minimisation and pseudonymisation. Masking helps meet these.
- **PCI DSS** requires protection of cardholder data, including masking the card number when it is displayed.
- **NHS Data Security and Protection Toolkit (DSPT)** sets security expectations for organisations handling patient data in the UK.
- **ISO/IEC 27001** sets out an information security management system, and its companion guidance, ISO/IEC 27002, lists data masking as a control.

Compliance failures can lead to substantial fines and loss of customer trust.

## Challenges for small and large organisations

Large organisations can fund security specialists and advanced tooling. Smaller ones often rely on third-party services, which brings its own risks, so providers need careful vetting. Whoever does the masking must also make sure it is genuinely irreversible and does not break the data's referential integrity.

## Why it matters

Customers expect their data to be handled responsibly. Masking lets organisations:

- Protect sensitive customer data
- Reduce the impact of a breach in non-production environments
- Support compliance with data protection regulations
- Keep development and testing efficient without using real data

## Conclusion

Data masking is a practical, widely used control for any organisation that handles sensitive data. It will not stop every attack, but it removes real data from the places where it does not need to be, and that shrinks the damage when something goes wrong.
