# Data input

Place the authorized course dataset in this directory as `catsvdogs.csv`. The raw CSV is intentionally excluded from version control because its original publisher, survey date, methodology, and redistribution terms were not documented in the coursework materials. The analysis is reproducible locally with the original course file.

The archived CSV is identified by SHA-256: `a53da6d3a66d30abe2ba1d9f22f117826931a1c6496fc742a206608fda2cca6c`.

Required columns:

- `Location`: state or District of Columbia name.
- `Percentage of households with pets`: share of all households owning at least one pet (percent, 0–100).
- `Percentage of Dog Owners`: share of households owning a dog (percent, 0–100).
- `Percentage of Cat Owners`: share of households owning a cat (percent, 0–100).

The CSV also contains household and animal counts; these are not used in the portfolio analysis. There is a trailing unnamed empty column and one wholly blank record. The analysis drops the blank geographic record and validates the four required fields. The 49 usable geography records cover the 48 contiguous states and Washington, D.C.

The source values are historical course data, not a verified current estimate of pet ownership. No survey weights or standard errors are available.
