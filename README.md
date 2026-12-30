# Cats vs Dogs: A Statistical Look at Pet Ownership

**Shannon Storts · Exploratory data analysis · R / ggplot2**

Which pets are more common in different U.S. locations, and how do dog and cat ownership rates vary together?

This project originated in my April 2025 DAT 301 (Exploring Data in R and Python) coursework at Arizona State University. The original R Markdown slide presentation used ggplot2 and Plotly to explore geographic pet-ownership rates. This later portfolio adaptation retains the original analytical questions, uses a reproducible R script, adds explicit input validation and a correlation sensitivity check, and presents three static figures. The portfolio packaging and code refinements were AI-assisted; the original coursework remains intact.

## Findings at a glance

| Finding | Result |
|---|---:|
| Geographic records analyzed | 49 (48 contiguous states and D.C.) |
| More households reported dogs | 39 of 49 locations (79.6%) |
| More households reported cats | 9 of 49 locations (18.4%) |
| Equal reported rates | 1 (Delaware, 33.7% each) |
| Highest overall pet ownership | Vermont, 70.8% |
| Largest dog-leading gap | Arkansas, +17.3 percentage points |
| Largest cat-leading gap | Maine and Vermont, −11.8 percentage points |
| Pearson correlation | +0.377 across 49 locations; +0.148 excluding D.C. |

These are **descriptive findings from the historical course dataset**, not current national survey estimates.

## Visual findings

### 1. Which locations report the highest overall pet ownership?

![Horizontal bar chart ranking Vermont, New Mexico and South Dakota among the top ten locations by households with pets.](figures/top-pet-ownership.png)

The ranking uses the dataset's reported percentage of households with any pet rather than adding cat and dog rates. A household may own both species, so adding those percentages does not estimate the share of unique pet-owning households.

### 2. Do dog and cat ownership rates move together?

![Scatterplot showing dog ownership versus cat ownership, an equality line, and D.C. labeled at low ownership rates.](figures/dog-cat-relationship.png)

The full dataset shows a modest positive association (Pearson r = 0.377). D.C. is distinct from the state clusters; excluding it as a sensitivity check lowers the correlation to 0.148. This suggests the overall relationship is weak and sensitive to an influential geography, not a strong predictive or causal relationship. The dashed diagonal represents equal rates, not a regression fit.

### 3. Where does one pet category lead most clearly?

![Diverging bar chart of five dog-leading and five cat-leading geographies, showing percentage-point differences.](figures/ownership-gap.png)

The gap is calculated as **dog ownership percentage − cat ownership percentage**. Positive gaps indicate a higher share of dog-owning households; negative gaps indicate a higher share of cat-owning households. Arkansas has the largest dog-leading gap; Maine and Vermont tie for the largest cat-leading gap. This metric describes reported household ownership, not individual preference or total animal populations.

## Methodology

1. Import the original course CSV as geographic observations and select four required fields: location and reported household percentages for any pet, dogs and cats.
2. Remove one blank location record; validate nonempty and unique geography names and percentages in the 0–100 range.
3. Rank overall pet ownership directly from its reported household rate.
4. Calculate the signed dog–cat gap in percentage points and count the higher-rate category for each location.
5. Compare rates using Pearson's correlation and a scatterplot with an equality reference line. Recalculate excluding D.C. as a sensitivity check.
6. Export three charts and an aggregate text summary.

Every geography receives equal weight. The average across locations (36.97% dog ownership and 31.64% cat ownership) is not a U.S. household-weighted estimate.

## Reproduce the analysis

Prerequisites: R and the `ggplot2` package. Verified locally with R 4.5.2 and ggplot2 4.0.1. If ggplot2 is not already installed, it can be installed separately in an R session using `install.packages("ggplot2")`.

From the repository root with an authorized copy of the historical course CSV placed at `data/catsvdogs.csv`:

```bash
Rscript analysis/pet_ownership.R data/catsvdogs.csv figures outputs
```

The script regenerates the charts and [aggregate analysis summary](outputs/summary.txt). A different input path can be passed as the first argument.

## Repository contents

```text
analysis/pet_ownership.R     Reproducible, validated R analysis
data/README.md               Input schema, provenance and local-use instructions
figures/                     Three generated analytical charts
outputs/summary.txt           Verified aggregate output
.gitignore                    Excludes raw input and private coursework assets
```

## Data source and limitations

The local input is the `catsvdogs.csv` used in the original DAT 301 assignment. Original publisher, exact survey year, sampling methodology and redistribution permissions could not be established from the coursework. No raw data are distributed here; the CSV and original course assets are ignored in version control pending a rights review. See [data notes](data/README.md) for the file identifier and required fields.

The dataset covers the 48 contiguous states and Washington, D.C. (not Alaska or Hawaii). The rates may overlap because households can own both cats and dogs. Observations are geographic aggregates and cannot support conclusions about individual households. No survey weights, uncertainty estimates or demographic variables are available. Future work could compare documented contemporary survey data and examine potential influences such as urbanization, income and region.

The original coursework submission recorded an [RPubs presentation link](http://rpubs.com/S_O_S/cats-vs-dogs-data-analysis); its current public availability has not been verified. Original coursework was created in R Markdown, and the later portfolio version uses R rather than a claimed Python or machine-learning implementation.
