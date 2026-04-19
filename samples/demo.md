---
title: "Quarterly Risk Review"
subtitle: "Reliability, incident posture, and capacity outlook for the three months ending March 2026."
date: "2026-04-18"
---

# Executive Summary

Revenue expanded 18 percent year-on-year, with the enterprise segment carrying
the weight of the result. Retention held inside its historical band. Three
operational incidents breached the availability objective, all of which were
resolved inside an hour, and none of which carried customer-facing revenue
impact. The picture for the second quarter is broadly continuous: same
posture, tighter instrumentation, one structural investment in APAC synthetic
probing.

### Headline Numbers

The table below consolidates the metrics most frequently requested during the
Q1 board review. Detail on each incident follows in the Methodology section.

| Region | Incidents | Mean TTR (min) | SLO Burn (%) |
| :----- | --------: | -------------: | -----------: |
| North America | 2 | 34 | 0.8 |
| EMEA          | 1 | 19 | 0.3 |
| APAC          | 0 | —  | 0.0 |

## Key Findings

- Growth in the enterprise segment is concentrated in three accounts that now
  represent 41 percent of recurring revenue. Concentration risk is flagged
  and forwarded to the Finance Committee.
- Retention is inside the expected band, though the trailing 30-day
  churn figure is quietly trending upward. Not yet actionable, but worth
  watching.
- Incident count is low, but two of the three events originated in regions
  we do not fully instrument. This is the structural finding of the quarter.

> Every incident this quarter started as a test we had decided, in a previous
> quarter, not to run.

## Methodology

Observations are synthesised from production telemetry, post-incident
reviews, and the quarterly interviews conducted with on-call engineers.
Reference material is available in the team's internal runbook; see the
[reliability playbook](https://example.com/runbook) for the canonical
procedures invoked during each event.

### Incident Taxonomy

We classified each event by proximate cause and blast radius. Two of the
three incidents would not have been detected at the current probe cadence
without direct user reports — a category we treat as a latent reliability
gap rather than a closed event.

## Next Steps

1. Expand synthetic probes across APAC ahead of the Q2 partner launch.
2. Re-baseline alerting thresholds against Q1 traffic volumes.
3. Close the compliance memo referenced by Legal and circulate it with the
   Q2 board materials.
