### App Link - https://secondlook-uci-heart-disease-classification.streamlit.app/

# SecondLook: Heart Disease Risk Review

**A recall-first classification model and web app that flags patients who may have heart disease for further clinical review, built on the UCI Heart Disease data.**

**Live app:** https://secondlook-uci-heart-disease-classification.streamlit.app/

> **Status: pilot.** SecondLook is a decision-support prototype. It is not a medical device, has not been validated on current patients, and a clinician makes every final decision.

**Team:** Hemanth, Jonhatan, Preetham

---

## Contents
1. [The business problem](#1-the-business-problem)
2. [Our approach](#2-our-approach)
3. [What it solves](#3-what-it-solves)
4. [The app at a glance](#4-the-app-at-a-glance)
5. [Data and preparation](#5-data-and-preparation)
6. [Method](#6-method)
7. [Results](#7-results)
8. [Demo file walkthrough](#8-demo-file-walkthrough)
9. [Run it locally](#9-run-it-locally)
10. [Deploy on Streamlit Community Cloud](#10-deploy-on-streamlit-community-cloud)
11. [Project structure](#11-project-structure)
12. [Limitations](#12-limitations)
13. [Next steps](#13-next-steps)
14. [Data citation](#14-data-citation)

---

## 1. The business problem

Cardiovascular disease remains a leading cause of mortality, and clinicians lack reliable, data-driven tools to support early risk assessment. That gap carries a high clinical cost when a sick patient is missed.

Work-up capacity (stress tests, imaging, specialist review) is limited, so someone has to decide who is looked at first. Two mistakes are possible, and they are not equally costly:

| Mistake | Consequence |
|---|---|
| **Missed case**: a sick patient is cleared | Delayed treatment, often irreversible |
| **False alarm**: a healthy patient is flagged | An extra work-up, some anxiety, a used slot |

Because a miss costs far more than a false alarm, the whole project is built around **recall**: catching as many true cases as possible, and accepting some false alarms to do it.

## 2. Our approach

We train classification models to predict the **presence of heart disease** from structured patient data, prioritising recall so that high-risk patients are flagged for further review rather than being incorrectly cleared.

- **Target:** heart disease present (`num > 0`) vs. absent (`num = 0`).
- **Inputs (10):** age, sex, chest pain type, resting blood pressure, cholesterol, fasting blood sugar, resting ECG, maximum heart rate, exercise-induced angina, ST depression.
- **Output:** a flag (*flagged for review* / *not flagged*) and a model score, with the factors that drove the score.
- **Intended users and moment of use:** triage nurses and referral coordinators at intake or pre-referral, to order the queue for further review. A clinician decides what happens next.

```mermaid
flowchart LR
    A[UCI Heart Disease<br/>4 cohorts, 920 patients] --> B[Clean and validate]
    B --> C[80/20 stratified split<br/>736 train / 184 test]
    C --> D[Compare 3 models<br/>real only vs real + synthetic]
    D --> E[Threshold for ~90% recall<br/>from cross-validation]
    E --> F[Best CV PR-AUC deployed<br/>refit on all 920]
    F --> G[Streamlit app<br/>single patient, batch file, threshold explorer]
```

## 3. What it solves

| Need | What SecondLook does |
|---|---|
| Consistent first-pass triage | Same ten inputs, same rules, every patient |
| Don't clear a sick patient | Threshold set by cross-validation to reach about 90% recall |
| Incomplete records | Missing values are listed and the app **refuses to score**. It never fills gaps silently. |
| Bad data entry | Impossible values (cholesterol 0, age 150) are rejected. Unusual ones trigger a warning. |
| Thin training data (women, under-40s) | Shows how many similar patients the model has seen and warns when it is few |
| Trust and explainability | Score, threshold and per-factor contributions are shown together |
| Misreading a negative result | "Not flagged" is worded as *not a clearance* |
| Misreading a positive result | A flag is worded as "look closer", with false alarms expected and a clinician as the next step |
| Capacity planning | A threshold explorer shows flags, misses and false alarms per N patients, at your own prevalence and cost assumptions |

## 4. The app at a glance

**Try it:** https://secondlook-uci-heart-disease-classification.streamlit.app/

| Page | What you do there |
|---|---|
| **Overview** | See the business problem as a visual (a balance scale: a missed patient outweighs a false alarm), a 100-patient picture of catches and false alarms from real test results, who the model has seen (age and sex by cohort), the real-vs-augmented comparison, and the built-in safeguards |
| **Assess a patient** | (1) Load a real case from the held-out test set: **Hit**, **Correct clear**, **Miss**, **False alarm**, plus safeguard cases (**Thin data**, **Missing value**, **Impossible entry**). (2) Set your own values with sliders and a *Not available* switch per field, and watch an animated dial show the score against the flag threshold. (3) See where the patient sits among real test patients, what pushed the score, and a 2x2 grid of real hits, misses and false alarms. |
| **Score a file** | Upload a CSV (or load the demo file). Every row is scored or given a clear reason it was not. Shows counts, a filterable table, a score distribution and, if the file includes outcomes, recall, specificity, precision and misses. Download the results. |
| **Choose a threshold** | Sliders for threshold, prevalence and cost ratio. Shows flags, misses, false alarms and expected cost per N patients. |
| **Model details** | Model comparison, cohort tables, age and sex coverage, intended use and limits |

### Screenshots

Save your screenshots in `docs/screenshots/` with these names and they will appear here.

| | |
|---|---|
| ![Overview](docs/screenshots/01_overview.png) | ![Business problem](docs/screenshots/02_business_problem.png) |
| *Overview: hero and headline numbers* | *Overview: why a missed patient outweighs a false alarm* |
| ![Real cases](docs/screenshots/03_real_cases.png) | ![Dial and inputs](docs/screenshots/04_assess_dial.png) |
| *Assess a patient: real Hit / Miss / False alarm cases* | *Assess a patient: sliders and live score dial* |
| ![Score a file](docs/screenshots/05_score_file.png) | ![File performance](docs/screenshots/06_file_performance.png) |
| *Score a file: results and rejected rows* | *Score a file: performance on rows with outcomes* |

### How the app answers the usual questions

- **Who uses it, and when?** Triage nurses and referral coordinators, at intake or pre-referral.
- **What if a test value is missing?** The app lists what is missing and does not score. It never fills in a value silently at prediction time.
- **Does it catch implausible entries?** Yes. Cholesterol 0 or age 150 is rejected with a reason. Unusual but possible values give a warning.
- **What about patients unlike the training data?** It counts similar patients (same sex, within 5 years of age) and warns when fewer than 30.
- **Classification or probability?** A flag and a score. The score ranks patients and is **not** a calibrated probability.
- **Can a negative be read as a clearance?** No. The app says "not flagged" is not a clearance and shows real misses.
- **What about false alarms?** The app says a flag means "look closer", expects false alarms, and points to a clinician as the next step.

## 5. Data and preparation

**Source:** [UCI Heart Disease dataset](https://archive.ics.uci.edu/dataset/45/heart+disease), using all four processed cohorts. **920 patients** in total.

| Cohort | Patients | Mean age | % female | % with disease | % cholesterol missing or 0 |
|---|---|---|---|---|---|
| Cleveland | 303 | 54.4 | 32.0 | 45.9 | 0 |
| Hungarian | 294 | 47.8 | 27.6 | 36.1 | 7.8 |
| Switzerland | 123 | 55.3 | 8.1 | 93.5 | 100 |
| VA | 200 | 59.4 | 3.0 | 74.5 | 28 |

Overall about 20% of patients are women, about 7% are under 40, and ages run from 28 to 77.

**Cleaning and design decisions**

- Cholesterol `0` and resting blood pressure `0` in the raw files are treated as **missing**, not as measurements.
- `ca`, `thal` and `slope` are **excluded**. They are missing for most patients and need specialised tests that an intake user rarely has.
- The cohort (`source`) is kept for analysis but is **never a model input**.
- The **Framingham** dataset was considered and not merged. It predicts a different outcome (10-year CHD risk), so combining it with disease presence would mix two different questions.
- `data_prep.py` is the original loading and augmentation script. The reusable versions live in `heart_core.py`.

## 6. Method

1. **Split first.** 80/20 stratified split of real records (736 train / 184 test) before anything is generated.
2. **Preprocessing inside the model pipeline.** Median imputation and scaling for numeric fields. Most-frequent imputation and one-hot encoding for categorical fields. Fitted on training data only.
3. **Augmentation experiment.** Synthetic training rows come from a **smoothed bootstrap** of real training rows (same outcome class, small noise on continuous values). They are generated from the training portion only, and inside each cross-validation fold. Augmented training sets are 10,000 rows (736 real + 9,264 synthetic). The test set stays real.
4. **Models compared.** Logistic regression, random forest, XGBoost, each on real-only and augmented training.
5. **Threshold.** The highest threshold that still reaches 90% recall on out-of-fold training predictions. The test set is not used to choose it. The deployed threshold is **0.34**.
6. **Selection.** The deployed configuration is the one with the best cross-validated PR-AUC: **logistic regression, real data only**.
7. **Final model.** Refit on all 920 real records. The test figures below come from the train-split model.
8. **Example cases.** `train.py` also picks real held-out patients that illustrate a hit, a correct clear, a miss and a false alarm, plus the least-represented real patient. These feed the "real case" cards. The final model saw these patients in its refit, so they illustrate behaviour and do not prove accuracy.

## 7. Results

Held-out real test set: **184 patients**, never used for training or for choosing the threshold.

| Model | Training data | CV PR-AUC | Test recall | Test specificity | Test precision | Test ROC-AUC |
|---|---|---|---|---|---|---|
| **Logistic regression** | **real only (deployed)** | **0.862** | **0.941** | **0.659** | **0.774** | **0.923** |
| Logistic regression | real + synthetic | 0.861 | 0.941 | 0.659 | 0.774 | 0.923 |
| Random forest | real only | 0.848 | 0.941 | 0.671 | 0.780 | 0.914 |
| Random forest | real + synthetic | 0.846 | 0.941 | 0.707 | 0.800 | 0.904 |
| XGBoost | real only | 0.850 | 0.931 | 0.659 | 0.772 | 0.909 |
| XGBoost | real + synthetic | 0.845 | 0.931 | 0.634 | 0.760 | 0.912 |

**How to read it**

- **About 94 in 100 patients with disease are flagged.** About 34 in 100 patients without disease are flagged too. That is the price of recall.
- **Augmentation made no real difference.** Synthetic rows are resampled from real patients, so they add no new information. All metrics are reported on real patients only.
- **The model differences are within noise.** With 184 test patients, recall of 0.94 could plausibly be anywhere from about 0.88 to 0.97. We chose logistic regression because it scored best in cross-validation and is the easiest to explain.
- **Precision depends on how common disease is.** The training data is 55% disease. In a population where disease is rarer, a larger share of flags would be false alarms. The *Choose a threshold* page shows this.

## 8. Demo file walkthrough

`secondlook_demo.csv` (41 patients, with deliberately messy rows) is a quick way to see every behaviour. Upload it on **Score a file**.

| Outcome | Count | Why |
|---|---|---|
| Rows | 41 | |
| Scored | 37 | Complete and plausible |
| Flagged for review | 19 | 51% of scored rows |
| Incomplete | 2 | Cholesterol missing (P037, P038). Not scored. |
| Rejected | 2 | Cholesterol 0 (P039) and age 150 (P041). Reason shown. |

Because the file includes real outcomes, the page grades itself: **recall 86%** (12 of 14 sick patients flagged), **specificity 68%**, **precision 63%**, **2 cases missed**, and 7 false alarms. One miss is **P021**, who was not flagged (score 0.06) but had disease. These figures look better than they would on new patients, because the final model was trained on these records. The app says so on the page.

## 9. Run it locally

You need mamba (Miniforge) and Git.

**1. Get the code**
```bash
git clone https://github.com/preetham13181/uci-heart-disease-classification.git
cd uci-heart-disease-classification
```

**2. Create the environment**
```bash
mamba env create -f environment.local.yml
mamba activate uci_heart_disease_env
export PYTHONNOTUSERSITE=1
```

If you do not have `environment.local.yml`, create it in the repo root:
```yaml
name: uci_heart_disease_env
channels:
  - conda-forge
dependencies:
  - python=3.11
  - pip
  - numpy>=1.24
  - pandas>=2.0
  - scikit-learn>=1.3
  - xgboost>=2.0
  - llvm-openmp
  - joblib>=1.3
  - pytest
  - streamlit>=1.35
```

**3. Check you are using the right Python**
```bash
which python    # should end in .../envs/uci_heart_disease_env/bin/python
```
If it shows `/usr/local/bin/python`, call the environment's Python by its full path in every command below: `~/miniforge3/envs/uci_heart_disease_env/bin/python`

**4. Get the data**

`train.py` uses `data/uci_heart_combined.csv` if it exists, and otherwise downloads the four UCI files. If your network blocks the download (an SSL certificate error), create the CSV from the files on another machine or in Colab and place it at `data/uci_heart_combined.csv`. It should have 920 rows and 15 columns (the 14 UCI fields plus `source`):
```bash
python -c "import pandas as pd; d=pd.read_csv('data/uci_heart_combined.csv'); print(d.shape)"   # (920, 15)
```

**5. Train and save the model**
```bash
python train.py
```
This compares all models, prints the results table, and writes to `artifacts/`: the saved model, statistics, metrics, test scores, the demo file and the example cases. It takes a few minutes.

**6. Check the artifacts are complete**
```bash
python -c "import heart_core as hc; print(hc.artifacts_ready())"   # True
```

**7. Start the app**
```bash
python -m streamlit run app.py
```
Open http://localhost:8501. Stop it with `Ctrl+C`.

**8. (Optional) run the tests**
```bash
python -m pytest tests
```

### Troubleshooting

| Symptom | Fix |
|---|---|
| XGBoost cannot load `libomp.dylib` (Mac) | Use the mamba environment (it includes `llvm-openmp`), or `brew install libomp` |
| `No module named 'numpy._core'` | The model was saved and loaded with different Python versions. Retrain and run everything with the same environment's Python |
| `SSL CERTIFICATE_VERIFY_FAILED` while downloading | Use the committed CSV approach in step 4 |
| `No module named streamlit` | `mamba install -n uci_heart_disease_env -c conda-forge streamlit` |
| App says model files are missing or out of date | Run `train.py`, then check `artifacts_ready()` prints `True` |
| "No example cases" on Assess a patient | `artifacts/examples.json` is missing or the cloud has an old `heart_core.py`. Re-run `train.py`, then commit and push both |

## 10. Deploy on Streamlit Community Cloud

The app never trains on the cloud. It loads model files that are committed to the repo, so it starts quickly.

1. Run `train.py` locally with the same Python you will deploy with (see section 9, step 5).
2. Commit the code, data and model files. The model files are git-ignored by default, so add them by force:
   ```bash
   git add app.py heart_core.py train.py requirements.txt data/uci_heart_combined.csv
   git add -f artifacts/model.joblib artifacts/stats.json artifacts/metrics.json \
              artifacts/test_scores.csv artifacts/sample_patients.csv artifacts/examples.json
   git commit -m "Update app and model files"
   git push
   ```
3. At [share.streamlit.io](https://share.streamlit.io) choose **Create app**, pick the repository and branch `main`, set the main file to `app.py`, and in advanced settings choose **Python 3.11**.
4. Keep `requirements.txt` slim and pinned to the versions you trained with. The cloud app only loads the model, so XGBoost is not needed there:
   ```
   streamlit==1.67.0
   pandas==3.1.2
   numpy==2.4.6
   scikit-learn==1.9.1
   joblib==1.6.0
   ```
   Print your versions with the environment's Python:
   ```bash
   python -c "import streamlit, pandas, numpy, sklearn, joblib; print(streamlit.__version__, pandas.__version__, numpy.__version__, sklearn.__version__, joblib.__version__)"
   ```
5. The cloud builds from `requirements.txt`. Keep the conda file named `environment.local.yml`: a file called `environment.yml` makes the cloud build with conda, which is slow.
6. After any retraining, commit the new `artifacts/` files and reboot the app.

## 11. Project structure

```
app.py                   Streamlit app (pages, layout, charts)
heart_core.py            Cleaning, augmentation, validation, scoring, explanations
train.py                 Model comparison, threshold selection, saves artifacts/
data_prep.py             Original data loading and augmentation script
requirements.txt         Packages for Streamlit Community Cloud
environment.local.yml    Packages for local development with mamba
tests/                   Unit tests for validation, scoring and augmentation
data/                    uci_heart_combined.csv (combined UCI cohorts, 920 rows)
artifacts/               model.joblib, stats.json, metrics.json, test_scores.csv,
                         sample_patients.csv, examples.json (generated by train.py)
docs/screenshots/        Images used in this README
.streamlit/              App theme
```

## 12. Limitations

- **Small, old, multi-site data.** 920 patients from four hospitals, recorded decades ago. Not representative of current populations.
- **Women and under-40s are under-represented.** About 20% of patients are women and about 7% are under 40. Scores are less reliable there, and the app says so.
- **The cohorts differ a lot.** Switzerland and VA are mostly disease cases, and Switzerland has no cholesterol values. The model may partly learn which hospital a patient came from.
- **Scores are not probabilities.** They rank patients and are not calibrated.
- **No external or prospective validation.** The test set is a random split of the same pooled data, so it does not show how the model would perform at a new hospital.
- **Excluded features.** `ca`, `thal` and `slope` could add accuracy but need specialised tests.
- **Demo-file figures are optimistic.** The final model was refit on all records, including those in the demo file.

## 13. Next steps

- Hold out a whole hospital cohort in turn (train on three, test on one) to estimate transfer to a new site.
- Calibrate the score into a true probability.
- Check performance separately for women and younger patients.
- Validate prospectively on current patients from the target site.
- Decide the flag threshold with clinicians, using their own capacity and cost trade-offs.
- Complete the regulatory review that decision-support software requires before any real use.

## 14. Data citation

Janosi, A., Steinbrunn, W., Pfisterer, M., Detrano, R. (1989). *Heart Disease*. UCI Machine Learning Repository. https://archive.ics.uci.edu/dataset/45/heart+disease
