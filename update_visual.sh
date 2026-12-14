#!/usr/bin/env bash
# Visual update: new "Assess a patient" page with real example cases. Overwrites app.py, heart_core.py, train.py (backups saved as .bak).
set -e
[ -f app.py ] && cp app.py app.py.bak
cat > app.py <<'PYEOF'
import altair as alt
import numpy as np
import pandas as pd
import streamlit as st

import heart_core as hc

APP_NAME = "SecondLook"
st.set_page_config(page_title=APP_NAME, layout="wide")

INK, TEAL, SLATE, AMBER, BLUE, RED = "#0F2740", "#0F766E", "#5F6F81", "#B45309", "#2563A8", "#B42318"

CSS = """
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap">
<style>
html, body, [class*="css"], .stMarkdown, button, input, select, textarea {font-family: 'Inter', -apple-system, 'Segoe UI', sans-serif !important;}
[data-testid="stToolbar"], [data-testid="stDecoration"], #MainMenu, footer {visibility: hidden; height: 0;}
header[data-testid="stHeader"] {background: transparent;}
.block-container {padding: 4.5rem 2.6rem 3rem 2.6rem; max-width: 1180px;}
section[data-testid="stSidebar"] {background: #FFFFFF; border-right: 1px solid #E4EAF0;}
section[data-testid="stSidebar"] .block-container {padding: 1.6rem 1.1rem;}
.brand {font-size: 1.35rem; font-weight: 700; color: %INK%; letter-spacing: -.2px;}
.brand span {color: %TEAL%;}
.brand-sub {font-size: .78rem; color: %SLATE%; margin: 2px 0 18px 0;}
.side-facts {font-size: .8rem; color: %SLATE%; line-height: 1.7; border-top: 1px solid #E4EAF0; padding-top: 12px; margin-top: 18px;}
.side-facts b {color: %INK%; font-weight: 600;}
.page-title {font-size: 1.85rem; font-weight: 700; color: %INK%; margin: 0; letter-spacing: -.4px;}
.page-sub {font-size: 1.0rem; color: %SLATE%; margin: 4px 0 14px 0;}
.notice {font-size: .8rem; color: #7A4B06; background: #FEF6E7; border: 1px solid #F6DFB0; border-radius: 8px;
         padding: 7px 12px; margin-bottom: 20px;}
.h2 {font-size: 1.3rem; font-weight: 700; color: %INK%; margin: 38px 0 2px 0; padding-left: 12px; border-left: 4px solid %TEAL%; letter-spacing: -.2px;}
.h2sub {font-size: .92rem; color: %SLATE%; margin: 2px 0 14px 16px;}
.gap-card {border-radius: 16px; padding: 30px 32px;}
.gap-card.dark {background: %INK%; color: #fff;}
.gap-card.light {background: #E9F5F3; border: 1px solid #C9E3DF; color: %INK%;}
.eyebrow {font-size: .72rem; font-weight: 700; letter-spacing: 1.2px; text-transform: uppercase; margin-bottom: 14px;}
.dark .eyebrow {color: #5EEAD4;} .light .eyebrow {color: %TEAL%;}
.big-text {font-size: 1.2rem; line-height: 1.65; font-weight: 500;}
.dark mark {background: rgba(251,191,36,.22); color: #FDE68A; padding: 1px 5px; border-radius: 4px;}
.light mark {background: rgba(15,118,110,.16); color: #0B5D56; padding: 1px 5px; border-radius: 4px;}
.grp {background: #fff; border: 1px solid #E4EAF0; border-radius: 16px; padding: 22px 24px 8px 24px; border-top: 5px solid var(--c);}
.grp .gt {font-size: .74rem; font-weight: 700; letter-spacing: 1.1px; text-transform: uppercase; color: var(--c); margin-bottom: 16px;}
.gi {display: flex; gap: 13px; margin-bottom: 18px;}
.tick {flex: none; width: 24px; height: 24px; border-radius: 50%; background: var(--t); color: var(--c); display: flex;
       align-items: center; justify-content: center; font-size: .82rem; font-weight: 700; margin-top: 1px;}
.gi b {display: block; font-size: .96rem; color: %INK%; margin-bottom: 3px;}
.gi .d {display: block; font-size: .87rem; color: #4A5B6D; line-height: 1.55;}
.page-title, .page-sub, .notice, .h2, .h2sub, .card, .card *, .kpi, .kpi *, .step, .step *, .result, .result *,
.panel, .panel *, .gap-card, .gap-card *, .grp, .grp *, .brand, .brand-sub, .side-facts, .side-facts *, .cover,
.meter-note, .fine, .legend, .quote, .quote * {font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'SF Pro Text', 'Segoe UI', Roboto, sans-serif !important;}
.grid {display: grid; gap: 14px; margin: 4px 0 8px 0;}
.g2 {grid-template-columns: repeat(2, 1fr);} .g3 {grid-template-columns: repeat(3, 1fr);}
.g4 {grid-template-columns: repeat(4, 1fr);} .g5 {grid-template-columns: repeat(5, 1fr);}
@media (max-width: 950px) {.g3, .g4, .g5 {grid-template-columns: repeat(2, 1fr);} }
@media (max-width: 600px) {.grid {grid-template-columns: 1fr;} }
.card {background: #fff; border: 1px solid #E4EAF0; border-radius: 12px; padding: 18px 20px;}
.card .ct {margin: 0 0 8px 0; font-size: 1rem; font-weight: 600; color: %INK%;}
.card p, .card li {font-size: .9rem; color: #3B4C5E; line-height: 1.55; margin: 0 0 6px 0;}
.card ul {padding-left: 18px; margin: 0;}
.kpi {background: #fff; border: 1px solid #E4EAF0; border-radius: 12px; padding: 16px 18px;}
.kpi .l {font-size: .74rem; font-weight: 600; text-transform: uppercase; letter-spacing: .5px; color: %SLATE%;}
.kpi .v {font-size: 1.9rem; font-weight: 700; color: %INK%; line-height: 1.2; margin-top: 4px;}
.kpi .s {font-size: .8rem; color: %SLATE%; margin-top: 2px; line-height: 1.35;}
.step {background: #fff; border: 1px solid #E4EAF0; border-radius: 12px; padding: 16px 16px;}
.step .n {width: 26px; height: 26px; border-radius: 50%; background: %TEAL%; color: #fff; font-weight: 600;
          font-size: .85rem; display: flex; align-items: center; justify-content: center; margin-bottom: 8px;}
.step .t {font-weight: 600; font-size: .92rem; color: %INK%;}
.step .d {font-size: .82rem; color: %SLATE%; margin-top: 2px; line-height: 1.4;}
.result {border-radius: 12px; padding: 18px 22px; border: 1px solid #E4EAF0; background: #fff; margin-bottom: 12px;}
.result.flag {border-left: 6px solid %AMBER%; background: #FFFAF2;}
.result.noflag {border-left: 6px solid %BLUE%; background: #F5F9FE;}
.result.stop {border-left: 6px solid %RED%; background: #FEF5F4;}
.result .rt {margin: 0 0 8px 0; font-size: 1.2rem; font-weight: 700; color: %INK%;}
.result p {margin: 5px 0; font-size: .9rem; color: #3B4C5E; line-height: 1.5;}
.meter {position: relative; height: 12px; background: #E4EAF0; border-radius: 6px; margin: 14px 0 6px 0;}
.meter-fill {height: 12px; border-radius: 6px; background: %INK%;}
.meter-mark {position: absolute; top: -5px; width: 3px; height: 22px; background: %AMBER%; border-radius: 2px;}
.meter-note {display: flex; justify-content: space-between; font-size: .78rem; color: %SLATE%;}
.fine {font-size: .78rem; color: %SLATE%; line-height: 1.5;}
[data-testid="stCheckbox"] label p {font-size: .8rem; color: %SLATE%;}
[data-testid="stVerticalBlockBorderWrapper"] {border-radius: 12px;}
.stButton > button {border-radius: 8px; font-size: .82rem; padding: .25rem .6rem;}

.dots {display: grid; grid-template-columns: repeat(10, 20px); gap: 8px; margin: 12px 0 10px 0;}
.dot {width: 20px; height: 20px; border-radius: 50%;}
.d-ok {background: %TEAL%;} .d-miss {background: %RED%;} .d-fa {background: %AMBER%;} .d-clear {background: #CBD5E1;}
.panel {background: #fff; border: 1px solid #E4EAF0; border-radius: 14px; padding: 20px 22px;}
.panel .big {font-size: 2.3rem; font-weight: 700; color: %INK%; line-height: 1.1;}
.panel .cap {font-size: .92rem; color: #3B4C5E; line-height: 1.5;}
.legend {font-size: .78rem; color: %SLATE%; display: flex; gap: 14px; flex-wrap: wrap; margin-top: 6px;}
.legend i {display: inline-block; width: 10px; height: 10px; border-radius: 50%; margin-right: 5px;}
.quote {background: #fff; border: 1px solid #E4EAF0; border-left: 5px solid %TEAL%; border-radius: 12px; padding: 18px 22px;
        font-size: 1.0rem; line-height: 1.6; color: #24384D;}
.quote small {display: block; font-size: .72rem; font-weight: 600; letter-spacing: .6px; text-transform: uppercase;
              color: %TEAL%; margin-bottom: 6px;}
.cover {background: #F0F7F6; border: 1px solid #CFE5E2; border-radius: 10px; padding: 9px 13px; font-size: .84rem; color: #24504C; margin-top: 8px;}
.cover.thin {background: #FFF6E8; border-color: #F3D9A6; color: #7A4B06;}
.h3 {font-size: 1.02rem; font-weight: 700; color: %INK%; margin: 22px 0 8px 0;}
.ex {background: #fff; border: 1px solid #E4EAF0; border-top: 5px solid var(--c); border-radius: 12px; padding: 14px 16px 12px 16px; min-height: 196px; margin-bottom: 8px;}
.exb {display: inline-block; font-size: .68rem; font-weight: 700; letter-spacing: 1.2px; color: var(--c); background: var(--t); padding: 3px 9px; border-radius: 20px;}
.exa {font-size: 2rem; font-weight: 700; color: %INK%; margin: 8px 0 0 0; line-height: 1.1;}
.exs {font-size: 1.3rem; color: var(--c); margin-right: 8px;}
.ext {font-size: .92rem; font-weight: 600; color: %INK%; margin-top: 2px;}
.exd {font-size: .78rem; color: %SLATE%; margin-top: 6px; line-height: 1.45;}
.exm {font-size: .78rem; color: #3B4C5E; margin-top: 8px; line-height: 1.45; border-top: 1px dashed #E0E6ED; padding-top: 7px;}
.exc {font-size: .7rem; color: %SLATE%; margin-top: 5px; text-transform: none;}
.cm {display: grid; grid-template-columns: 90px 1fr 1fr; gap: 6px; align-items: stretch; text-align: center;}
.cmh {font-size: .74rem; font-weight: 600; color: %SLATE%; padding: 4px 0; border-bottom: 3px solid transparent;}
.cmh.on {color: %INK%; border-bottom-color: %INK%;}
.cmr {font-size: .74rem; font-weight: 600; color: %SLATE%; display: flex; align-items: center; justify-content: flex-end; padding-right: 6px;}
.cmc {border-radius: 10px; padding: 12px 6px; border: 2px solid transparent;}
.cmc .n {font-size: 1.7rem; font-weight: 700; line-height: 1.1;}
.cmc .k {font-size: .72rem; font-weight: 600; margin-top: 2px;}
.cmc.g {background: #E3F3F1; color: %TEAL%;} .cmc.r {background: #FBE7E4; color: %RED%;}
.cmc.a {background: #FDF0DC; color: %AMBER%;} .cmc.b {background: #E3EEF9; color: %BLUE%;}
.cmc.on {border-color: %INK%; box-shadow: 0 0 0 3px rgba(15,39,64,.12); transform: scale(1.04);}
.reality {border-radius: 12px; padding: 12px 16px; margin-bottom: 4px; border-left: 6px solid;}
.reality p {margin: 4px 0 0 0; font-size: .86rem; line-height: 1.5; color: #2F4052;}
.rtag {font-size: .7rem; font-weight: 700; letter-spacing: 1.3px;}
.reality.hit {background: #E3F3F1; border-color: %TEAL%;} .reality.hit .rtag {color: %TEAL%;}
.reality.ok {background: #E3EEF9; border-color: %BLUE%;} .reality.ok .rtag {color: %BLUE%;}
.reality.miss {background: #FBE7E4; border-color: %RED%;} .reality.miss .rtag {color: %RED%;}
.reality.fa {background: #FDF0DC; border-color: %AMBER%;} .reality.fa .rtag {color: %AMBER%;}
.next {border-radius: 10px; padding: 10px 14px; font-size: .86rem; color: #2F4052; line-height: 1.5;}
.next b {display: block; font-size: .72rem; letter-spacing: 1.1px; text-transform: uppercase; margin-bottom: 2px;}
.next.flag {background: #FDF0DC;} .next.flag b {color: %AMBER%;}
.next.clear {background: #E3EEF9;} .next.clear b {color: %BLUE%;}
.next.stop {background: #FBE7E4;} .next.stop b {color: %RED%; font-size: .8rem; text-transform: none; letter-spacing: 0; margin-bottom: 6px;}
.pill2 {display: inline-block; background: #fff; border: 1px solid #F0C4BE; color: %RED%; font-size: .76rem; font-weight: 600; border-radius: 20px; padding: 3px 11px; margin: 3px 6px 0 0;}
.ex, .ex *, .cm, .cm *, .reality, .reality *, .next, .next *, .pill2, .h3 {font-family: 'Inter', -apple-system, 'Segoe UI', sans-serif !important;}
</style>
"""
for k, v in {"INK": INK, "TEAL": TEAL, "SLATE": SLATE, "AMBER": AMBER, "BLUE": BLUE, "RED": RED}.items():
    CSS = CSS.replace(f"%{k}%", v)
st.markdown(CSS, unsafe_allow_html=True)


def html(s):
    """Collapse indentation and blank lines so Markdown never treats the HTML as code."""
    return "".join(line.strip() for line in s.splitlines())


def show(s):
    st.markdown(html(s), unsafe_allow_html=True)


def kpi(label, value, sub=""):
    return f'<div class="kpi"><div class="l">{label}</div><div class="v">{value}</div><div class="s">{sub}</div></div>'


def card(title, body):
    return f'<div class="card"><div class="ct">{title}</div>{body}</div>'


def section(title, sub=""):
    show(f'<div class="h2">{title}</div>' + (f'<div class="h2sub">{sub}</div>' if sub else ""))


def group(title, color, tint, items):
    rows = "".join(f'<div class="gi"><span class="tick">&#10003;</span><div><b>{h}</b>'
                   f'<span class="d">{d}</span></div></div>' for h, d in items)
    return f'<div class="grp" style="--c:{color};--t:{tint}"><div class="gt">{title}</div>{rows}</div>'


def grid(n, items):
    show(f'<div class="grid g{n}">{"".join(items)}</div>')


def header(title, sub):
    show(f'<p class="page-title">{title}</p><p class="page-sub">{sub}</p>'
         '<div class="notice">Pilot decision-support tool. Not a medical device. '
         'A clinician makes every final decision.</div>')


def polish(chart):
    return (chart.configure_view(strokeWidth=0)
            .configure_axis(labelColor=SLATE, titleColor=SLATE, gridColor="#E8EDF2", domainColor="#CBD5E1",
                            labelFontSize=11, titleFontSize=11, titleFontWeight="normal")
            .configure_legend(labelColor=SLATE, titleColor=SLATE)
            .configure_title(color=INK, fontSize=13, anchor="start", fontWeight=600))


def fmt_val(f, v):
    return hc.CHOICES[f][int(v)] if f in hc.CHOICES else f"{v:g}"


@st.cache_resource(show_spinner="Loading the model...")
def get_artifacts():
    if not hc.artifacts_ready():
        st.error("The trained model files are missing or out of date. Run `python train.py` locally, "
                 "commit the `artifacts/` folder, and redeploy.")
        st.stop()
    return hc.load_artifacts()


art = get_artifacts()
stats, metrics, model = art["stats"], art["metrics"], art["model"]
deployed = metrics["results"][metrics["deployed"]]
test_m = deployed["test"]
THR = model["threshold"]
BASE_PREV = sum(c["pct_disease"] * c["n"] for c in stats["cohorts"].values()) / stats["n_total"] / 100

DEFAULTS = {"age": 55.0, "sex": 1, "cp": 4, "trestbps": 130.0, "chol": 240.0, "fbs": 0,
            "restecg": 0, "thalach": 150.0, "exang": 0, "oldpeak": 1.0}
for f, v in DEFAULTS.items():
    st.session_state.setdefault(f, v)
    st.session_state.setdefault(f"na_{f}", False)
st.session_state.setdefault("ops_thr", float(round(THR, 2)))
st.session_state.setdefault("ops_n", 1000)
st.session_state.setdefault("ops_prev", int(round(BASE_PREV * 100)))
st.session_state.setdefault("ops_ratio", 10)
st.session_state.setdefault("use_demo", False)
# Re-assigning keeps values alive while another page is showing.
for key in list(st.session_state.keys()):
    if key in DEFAULTS or key.startswith("na_") or key.startswith("ops_") or key == "use_demo":
        st.session_state[key] = st.session_state[key]

st.session_state.setdefault("page", "Overview")
PAGES = ["Overview", "Assess a patient", "Score a file", "Choose a threshold", "Model details"]
with st.sidebar:
    show(f'<div class="brand">Second<span>Look</span></div>'
         '<div class="brand-sub">Heart disease risk review</div>')
    page = st.radio("Go to", PAGES, label_visibility="collapsed", key="page")
    show(f'<div class="side-facts"><b>Model</b><br>{model["name"].replace("_", " ").capitalize()}<br>'
         f'<b>Built on</b><br>{stats["n_total"]} patients, 4 hospital cohorts<br>'
         f'<b>Flag threshold</b><br>{THR:.2f}</div>')


# ================================================================== OVERVIEW
HERO = """
<meta charset="utf-8">
<style>
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap');
* {box-sizing: border-box;}
body {margin: 0; font-family: 'Inter', -apple-system, 'Segoe UI', sans-serif;}
.hero {background: #0F2740; border-radius: 18px; color: #fff; padding: 36px 40px; display: grid;
       grid-template-columns: 1.3fr 1fr; gap: 30px; align-items: center; min-height: 330px; overflow: hidden;}
.tag {display: inline-block; font-size: 11px; font-weight: 600; letter-spacing: 1px; text-transform: uppercase;
      color: #5EEAD4; border: 1px solid rgba(94,234,212,.4); padding: 4px 10px; border-radius: 999px;}
h1 {font-size: 34px; line-height: 1.15; margin: 14px 0 12px 0; letter-spacing: -.5px; font-weight: 700;}
p {color: #C3D1E0; font-size: 15px; line-height: 1.6; margin: 0;}
.chips {display: flex; gap: 28px; margin-top: 22px; flex-wrap: wrap;}
.chip b {display: block; font-size: 28px; color: #fff; font-weight: 700;}
.chip span {font-size: 11px; color: #8FA6BD; text-transform: uppercase; letter-spacing: .6px;}
svg {width: 100%; height: auto; display: block;}
.line {stroke-dasharray: 1100; stroke-dashoffset: 1100; animation: draw 3.6s linear infinite;}
@keyframes draw {0% {stroke-dashoffset: 1100;} 70% {stroke-dashoffset: 0;} 100% {stroke-dashoffset: 0; opacity: .25;}}
.flag {font-size: 12px; fill: #FBBF24; font-weight: 600;}
@media (max-width: 760px) {.hero {grid-template-columns: 1fr; padding: 26px;} h1 {font-size: 26px;}}
</style>
<div class="hero">
  <div>
    <span class="tag">Pilot &middot; Heart disease risk review</span>
    <h1>Flag the high-risk patient before they are cleared by mistake.</h1>
    <p>%SENTENCE%</p>
    <div class="chips">
      <div class="chip"><b>%RECALL%</b><span>of true cases flagged</span></div>
      <div class="chip"><b>%N%</b><span>patients in training data</span></div>
      <div class="chip"><b>10</b><span>routine inputs</span></div>
    </div>
  </div>
  <div>
    <svg viewBox="0 0 420 240" role="img" aria-label="Heartbeat trace">
      <defs><pattern id="g" width="30" height="30" patternUnits="userSpaceOnUse">
        <path d="M30 0H0V30" fill="none" stroke="#1D3B5A" stroke-width="1"/></pattern></defs>
      <rect width="420" height="240" fill="url(#g)" rx="12"/>
      <path class="line" fill="none" stroke="#2DD4BF" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"
        d="M0,130 L70,130 L88,130 L100,96 L114,170 L128,34 L144,130 L210,130 L228,130 L240,100 L254,164 L268,52 L284,130 L350,130 L420,130"/>
      <circle cx="128" cy="34" r="6" fill="#FBBF24"/>
      <text class="flag" fill="#FBBF24" x="140" y="36">Flag for review</text>
    </svg>
  </div>
</div>
"""


def dots(n_a, cls_a, cls_b):
    return '<div class="dots">' + "".join(f'<div class="dot {cls_a}"></div>' for _ in range(n_a)) + \
           "".join(f'<div class="dot {cls_b}"></div>' for _ in range(100 - n_a)) + "</div>"


def go(target):
    st.session_state["page"] = target


def page_overview():
    recall, spec = test_m["recall"], test_m["specificity"]
    sentence = ("Cardiovascular disease remains a leading cause of mortality, and clinicians lack reliable, "
                "data-driven tools to support early risk assessment. Missing a sick patient carries a high "
                "clinical cost.")
    st.components.v1.html(HERO.replace("%SENTENCE%", sentence).replace("%RECALL%", f"{recall:.0%}")
                          .replace("%N%", str(stats["n_total"])), height=395)
    show('<div class="notice" style="margin-top:14px">Pilot decision-support tool. Not a medical device. '
         'A clinician makes every final decision.</div>')

    # ---- business problem (verbatim)
    section("The business problem", "Why this exists, and what we built to address it.")
    grid(2, [
        '<div class="gap-card dark"><div class="eyebrow">The gap</div><div class="big-text">Cardiovascular disease '
        'remains a leading cause of mortality, and clinicians lack reliable, data-driven tools to support early '
        'risk assessment, a gap that carries a <mark>high clinical cost when a sick patient is missed</mark>.</div></div>',
        '<div class="gap-card light"><div class="eyebrow">Our approach</div><div class="big-text">Classification '
        'models predict the <b>presence of heart disease</b> from structured patient data, '
        '<mark>prioritising recall</mark> so that high-risk patients are flagged for further review rather than '
        'being incorrectly cleared.</div></div>'])

    # ---- pictograms from real test results
    caught, cleared = int(round(recall * 100)), int(round(spec * 100))
    section("What that looks like for 100 patients", "Real results on patients the model never saw during training.")
    grid(2, [
        f'<div class="panel"><div class="big">{caught} of 100</div>'
        f'<div class="cap">patients who <b>have</b> heart disease are flagged for review.</div>'
        f'{dots(caught, "d-ok", "d-miss")}'
        f'<div class="legend"><span><i style="background:{TEAL}"></i>Flagged</span>'
        f'<span><i style="background:{RED}"></i>Missed ({100 - caught})</span></div></div>',
        f'<div class="panel"><div class="big">{100 - cleared} of 100</div>'
        f'<div class="cap">patients who <b>do not</b> have it are flagged anyway. This is the price of catching '
        f'most true cases.</div>'
        f'{dots(cleared, "d-clear", "d-fa")}'
        f'<div class="legend"><span><i style="background:#CBD5E1"></i>Left alone</span>'
        f'<span><i style="background:{AMBER}"></i>False alarm ({100 - cleared})</span></div></div>'])
    st.caption(f"From the held-out test set of {metrics['n_test']} real patients the model never trained on. "
               "A small sample, so read these as approximate.")

    # ---- how it works
    section("How it works", "From intake to a clinician's decision.")
    grid(4, [f'<div class="step"><div class="n">{n}</div><div class="t">{t}</div><div class="d">{d}</div></div>'
             for n, t, d in [(1, "Enter intake data", "Ten routine values per patient, one at a time or as a file."),
                             (2, "Entries are checked", "Impossible values are rejected. Missing ones are listed, never guessed."),
                             (3, "Score and flag", "A score and a flag, with the factors that drove it."),
                             (4, "Clinician decides", "A flag sends the patient for review. A clinician decides.")]])
    c1, c2, _ = st.columns([1, 1, 3])
    c1.button("Assess a patient", on_click=go, args=("Assess a patient",), key="cta1")
    c2.button("Score a file", on_click=go, args=("Score a file",), key="cta2")

    # ---- who the model has seen
    ages_all = [a for v in stats["ages_by_sex"].values() for a in v]
    n_f, n_all = len(stats["ages_by_sex"]["0"]), len(ages_all)
    under40 = sum(a < 40 for a in ages_all)
    section("Who the model has seen", "Where the data is thin, scores are less reliable, and the app says so.")
    grid(3, [kpi("Women in the data", f"{n_f / n_all:.0%}", "the model has far less to learn from here"),
             kpi("Patients under 40", f"{under40 / n_all:.0%}", "thin coverage for younger patients"),
             kpi("Age range", f"{min(ages_all):.0f} to {max(ages_all):.0f}", "outside this, the app warns")])
    rows = [{"Cohort": co.capitalize() if co != "va" else "VA", "Sex": "Female" if sx == "0" else "Male", "age": a}
            for co, d in stats["ages_by_cohort"].items() for sx, v in d.items() for a in v]
    chart = alt.Chart(pd.DataFrame(rows)).mark_bar().encode(
        x=alt.X("age:Q", bin=alt.Bin(step=5), title="Age"), y=alt.Y("count():Q", title="Patients"),
        color=alt.Color("Sex:N", scale=alt.Scale(range=[AMBER, BLUE]), title=None),
        tooltip=["Cohort", "Sex", "count()"]).properties(width=150, height=150).facet(facet=alt.Facet("Cohort:N", title=None), columns=4)
    st.altair_chart(polish(chart))
    st.caption("Age and sex by hospital cohort. When a patient falls where the data is thin, the app warns "
               "that the score is less reliable.")

    # ---- what we tested
    section("What we tested: real data only vs. adding synthetic rows", "Does generating extra training rows improve performance on real patients?")
    res = pd.DataFrame([{"Model": r["model"].replace("_", " ").capitalize(),
                         "Training": "Real only" if r["training"] == "real_only" else "With synthetic rows",
                         "PR-AUC": r["cv_pr_auc"]} for r in metrics["results"].values()])
    bars = alt.Chart(res).mark_bar(cornerRadiusEnd=3).encode(
        x=alt.X("Model:N", title=None, axis=alt.Axis(labelAngle=0)), xOffset="Training:N",
        y=alt.Y("PR-AUC:Q", scale=alt.Scale(domain=[0, 1]), title="Cross-validated PR-AUC"),
        color=alt.Color("Training:N", scale=alt.Scale(range=[TEAL, "#94A3B8"]), title=None),
        tooltip=["Model", "Training", "PR-AUC"]).properties(height=240)
    st.altair_chart(polish(bars))
    st.caption("Synthetic rows are resampled from real patients, so they add no new information. "
               "Performance was the same either way, and results are reported on real patients only.")

    # ---- safeguards
    section("Built-in safeguards", "Every limit is shown in the app, not buried in documentation.")
    grid(3, [
        group("Before it scores", TEAL, "#D5EEEA", [
            ("Missing test results", "If a value is not available, the app names it and does not score. It never fills gaps silently."),
            ("Implausible entries", "A cholesterol of 0 or an age of 150 is rejected with a clear message. Unusual but possible values trigger a warning."),
            ("Thin spots in the data", "Younger patients and women are under-represented. The app shows how many similar patients it has seen.")]),
        group("When you read the result", AMBER, "#FBE8D0", [
            ("Score and flag together", "You see the flag, the score and the threshold, plus the factors that pushed the score up or down."),
            ("No flag is not a clearance", "A negative result says so plainly and advises review if symptoms are present."),
            ("Expect false alarms", "The model favours recall, so some flags will be wrong. A flag means &quot;look closer&quot;, not &quot;diagnosed&quot;.")]),
        group("After the flag", BLUE, "#D8E6F5", [
            ("Who uses it, and when", "Triage nurses and referral coordinators at intake or pre-referral, to order the queue for review."),
            ("A clinician decides", "Flagged patients go to a clinician, who chooses confirmatory testing."),
            ("Tunable to capacity", "The threshold explorer shows flags, misses and false alarms for your own patient numbers.")])])


# ================================================================== ASSESS A PATIENT
KIND_META = {
    "hit": ("HIT", TEAL, "#E3F3F1", "Flagged, and had disease",
            "Model: flagged. Reality: disease confirmed."),
    "correct": ("CORRECT CLEAR", BLUE, "#E3EEF9", "Not flagged, and healthy",
                "Model: not flagged. Reality: no disease."),
    "miss": ("MISS", RED, "#FBE7E4", "Not flagged, but had disease",
             "Model: not flagged. Reality: disease. The risk to design around."),
    "false_alarm": ("FALSE ALARM", AMBER, "#FDF0DC", "Flagged, but healthy",
                    "Model: flagged. Reality: no disease. The cost of high recall."),
    "thin": ("THIN DATA", SLATE, "#EAEEF2", "Rare in the training data",
             "Model: scores, but warns the result is less reliable."),
    "missing": ("MISSING VALUE", SLATE, "#EAEEF2", "Cholesterol not measured",
                "Model: refuses to score and says what is missing."),
    "impossible": ("IMPOSSIBLE ENTRY", RED, "#FBE7E4", "Cholesterol typed as 0",
                   "Model: blocks the entry instead of scoring it."),
}
REALITY = {
    "hit": ("hit", "HIT", "The model flagged this patient and the record confirms heart disease. This is the outcome the tool is built for."),
    "correct": ("ok", "CORRECT CLEAR", "Not flagged, and no disease on record. Even so, a clear result is not a clearance."),
    "miss": ("miss", "MISS", "Not flagged, but this patient did have disease. No threshold removes these completely, which is why a clear result never closes the case."),
    "false_alarm": ("fa", "FALSE ALARM", "Flagged, but no disease on record. This is the price of favouring recall: a clinician looks, finds nothing, and that is acceptable."),
}


def build_examples():
    """Real held-out patients (from train.py) plus two edited copies that trigger the safeguards."""
    ex = {e["kind"]: e for e in art.get("examples", [])}
    out = {k: dict(features=e["features"], source=e.get("source", ""), na=(), score=e.get("score"),
                   n_similar=e.get("n_similar")) for k, e in ex.items()}
    base = ex.get("correct") or ex.get("hit")
    if base:
        out["missing"] = dict(features=dict(base["features"]), source=base.get("source", ""), na=("chol",),
                              score=None)
        f2 = dict((ex.get("hit") or base)["features"]); f2["chol"] = 0.0
        out["impossible"] = dict(features=f2, source=(ex.get("hit") or base).get("source", ""), na=(),
                                 score=None)
    order = ["hit", "correct", "miss", "false_alarm", "thin", "missing", "impossible"]
    return {k: out[k] for k in order if k in out}


def load_example(kind, e):
    for f in hc.FEATURES:
        v = e["features"][f]
        st.session_state[f] = int(v) if f in hc.CHOICES else float(v)
        st.session_state[f"na_{f}"] = f in e["na"]
    st.session_state["active"] = kind
    st.session_state["active_snapshot"] = {f: (None if f in e["na"] else float(e["features"][f]))
                                           for f in hc.FEATURES}


def ex_card(kind, e):
    badge, color, tint, title, line = KIND_META[kind]
    ft = e["features"]
    sex = "&#9794;" if int(ft["sex"]) == 1 else "&#9792;"
    cp = hc.CHOICES["cp"][int(ft["cp"])].split(" (")[0]
    extra = f'{e["n_similar"]} similar patients' if kind == "thin" and e.get("n_similar") is not None else \
        (e["source"].title() + " cohort" if e.get("source") else "")
    chol = "not measured" if "chol" in e["na"] else f'{ft["chol"]:.0f}'
    return (f'<div class="ex" style="--c:{color};--t:{tint}"><div class="exb">{badge}</div>'
            f'<div class="exa"><span class="exs">{sex}</span>{ft["age"]:.0f}</div>'
            f'<div class="ext">{title}</div>'
            f'<div class="exd">{cp} chest pain &middot; max HR {ft["thalach"]:.0f} &middot; chol {chol}</div>'
            f'<div class="exm">{line}</div><div class="exc">{extra}</div></div>')


def gauge_html(score, thr, state):
    """Animated half-circle gauge. state: flag | clear | none."""
    import math
    cx, cy, r = 150, 150, 112

    def pt(s, rad=r):
        t = math.pi * (1 - s)
        return cx + rad * math.cos(t), cy - rad * math.sin(t)

    def arc(s0, s1, color, w=20):
        x0, y0 = pt(s0); x1, y1 = pt(s1)
        return (f'<path d="M{x0:.1f},{y0:.1f} A{r},{r} 0 0 1 {x1:.1f},{y1:.1f}" fill="none" '
                f'stroke="{color}" stroke-width="{w}"/>')

    tx0, ty0 = pt(thr, r - 18); tx1, ty1 = pt(thr, r + 18)
    if state == "none":
        needle, big, small, col = "", "&mdash;", "NO SCORE YET", SLATE
        ang = -90
    else:
        ang = -90 + 180 * max(0, min(1, score))
        big, col = f"{score:.2f}", (AMBER if state == "flag" else BLUE)
        small = "FLAGGED FOR REVIEW" if state == "flag" else "NOT FLAGGED"
        needle = (f'<g class="nd" style="--a:{ang:.1f}deg"><line x1="{cx}" y1="{cy}" x2="{cx}" y2="{cy - 94}" '
                  f'stroke="{INK}" stroke-width="4" stroke-linecap="round"/></g>')
    return f"""<html><head><style>
body{{margin:0;font-family:Inter,-apple-system,'Segoe UI',sans-serif;background:#fff}}
.nd{{transform-origin:{cx}px {cy}px;transform:rotate(-90deg);animation:sw 1.1s cubic-bezier(.2,.9,.3,1) forwards}}
@keyframes sw{{to{{transform:rotate(var(--a))}}}}
@media (prefers-reduced-motion:reduce){{.nd{{animation:none;transform:rotate(var(--a))}}}}
.t{{font-size:11px;fill:{SLATE}}}
</style></head><body><svg viewBox="0 0 300 232" width="100%" height="232">
{arc(0, thr, "#CFE0F3")}{arc(thr, 1, "#F6D9A8")}
<line x1="{tx0:.1f}" y1="{ty0:.1f}" x2="{tx1:.1f}" y2="{ty1:.1f}" stroke="{AMBER}" stroke-width="3"/>
<text class="t" x="{pt(thr, r + 30)[0]:.0f}" y="{pt(thr, r + 30)[1]:.0f}" text-anchor="middle">flag at {thr:.2f}</text>
<text class="t" x="{cx - r}" y="{cy + 20}" text-anchor="middle">0</text>
<text class="t" x="{cx + r}" y="{cy + 20}" text-anchor="middle">1</text>
{needle}<circle cx="{cx}" cy="{cy}" r="8" fill="{INK}"/>
<text x="{cx}" y="{cy + 52}" text-anchor="middle" font-size="40" font-weight="700" fill="{INK}">{big}</text>
<text x="{cx}" y="{cy + 74}" text-anchor="middle" font-size="12" font-weight="700" letter-spacing="1.5" fill="{col}">{small}</text>
</svg></body></html>"""


def matrix_html(t, on_col, on_cell):
    def cell(key, n, name, cls):
        return (f'<div class="cmc {cls}{" on" if on_cell == key else ""}"><div class="n">{n}</div>'
                f'<div class="k">{name}</div></div>')
    return html(f"""<div class="cm"><div></div>
        <div class="cmh{" on" if on_col == "flag" else ""}">Model flagged</div>
        <div class="cmh{" on" if on_col == "clear" else ""}">Model did not flag</div>
        <div class="cmr">Had disease</div>{cell("hit", t["tp"], "Hits", "g")}{cell("miss", t["fn"], "Misses", "r")}
        <div class="cmr">No disease</div>{cell("false_alarm", t["fp"], "False alarms", "a")}{cell("correct", t["tn"], "Correct clears", "b")}
        </div><div class="fine">Real results on {t["tp"] + t["fn"] + t["fp"] + t["tn"]} held-out patients the model never trained on.</div>""")


def hist_df(scores):
    edges = np.linspace(0, 1, 21)
    rows = []
    for label, val in (("Had disease", 1), ("No disease", 0)):
        n, _ = np.histogram(scores.loc[scores["y"] == val, "score"], bins=edges)
        rows += [{"lo": edges[i], "hi": edges[i + 1], "n": int(n[i]), "group": label} for i in range(20)]
    return pd.DataFrame(rows)


def field(f):
    if f in hc.CHOICES:
        opts = list(hc.CHOICES[f])
        v = st.selectbox(hc.LABELS[f], opts, format_func=hc.CHOICES[f].get, key=f)
    else:
        integer = f != "oldpeak"
        v = st.number_input(hc.LABELS[f], min_value=-10.0, max_value=1000.0,
                            step=1.0 if integer else 0.1, format="%.0f" if integer else "%.1f", key=f)
    na = st.checkbox("Not available", key=f"na_{f}")
    return None if na else v


def page_patient():
    header("Assess a patient", "Load a real case, watch the model respond, then try your own values.")
    examples = build_examples()

    section("Start with a real case",
            "Patients from the held-out test set, picked to show every way the tool can land. Click one to load it.")
    if not examples:
        st.info("No example cases in the model files. Re-run train.py to create them.")
    main_kinds = [k for k in ("hit", "correct", "miss", "false_alarm") if k in examples]
    safe_kinds = [k for k in ("thin", "missing", "impossible") if k in examples]
    for kinds in (main_kinds, safe_kinds):
        if not kinds:
            continue
        for col, k in zip(st.columns(len(kinds)), kinds):
            with col:
                show(ex_card(k, examples[k]))
                st.button("Load this case", key=f"ex_{k}", on_click=load_example, args=(k, examples[k]),
                          use_container_width=True)
        if kinds is main_kinds and safe_kinds:
            show('<div class="h3">Safeguards in action</div>')

    inputs = {f: (None if st.session_state.get(f"na_{f}") else st.session_state.get(f)) for f in hc.FEATURES}
    res = hc.assess(inputs, art)
    active = st.session_state.get("active")
    matched = bool(active) and st.session_state.get("active_snapshot") == \
        {f: (None if inputs[f] is None else float(inputs[f])) for f in hc.FEATURES}

    section("What the model says")
    left, right = st.columns([1, 1.15], gap="large")
    with left:
        if res["scored"]:
            state = "flag" if res["flagged"] else "clear"
            st.components.v1.html(gauge_html(res["score"], THR, state), height=240)
            nxt = ("Send to a clinician to decide on confirmatory testing." if res["flagged"] else
                   "Not a clearance. Continue usual care and re-check if symptoms appear.")
            show(f'<div class="next {state}"><b>Next step</b>{nxt}</div>')
        else:
            st.components.v1.html(gauge_html(0, THR, "none"), height=240)
            pills = "".join(f'<span class="pill2">Missing: {hc.LABELS[m]}</span>' for m in res["missing"])
            pills += "".join(f'<span class="pill2">{e}</span>' for e in res["errors"])
            show(f'<div class="next stop"><b>No score. The model will not guess.</b>{pills}</div>')
    with right:
        if matched and active in REALITY and res["scored"]:
            cls, tag, txt = REALITY[active]
            show(f'<div class="reality {cls}"><div class="rtag">{tag}</div><p>{txt}</p></div>')
        elif matched and active in KIND_META and not res["scored"]:
            show(f'<div class="reality miss"><div class="rtag">{KIND_META[active][0]}</div>'
                 f'<p>{KIND_META[active][4]}</p></div>')
        elif matched and active == "thin":
            show(f'<div class="reality fa"><div class="rtag">THIN DATA</div><p>{KIND_META["thin"][4]}</p></div>')
        on_cell = active if (matched and active in REALITY and res["scored"]) else None
        on_col = ("flag" if res["flagged"] else "clear") if res["scored"] else None
        show('<div class="h3">How the model did on real patients</div>')
        show(matrix_html(test_m, on_col, on_cell))

    if res["scored"]:
        if inputs.get("age") is not None and inputs.get("sex") is not None:
            n_sim = hc.similar_count(inputs["age"], inputs["sex"], stats)
            thin = n_sim < hc.MIN_SIMILAR
            show(f'<div class="cover{" thin" if thin else ""}">Similar patients in the training data '
                 f'(same sex, within 5 years): <b>{n_sim}</b>'
                 f'{". The score is less reliable here." if thin else "."}</div>')
        for w in res["warnings"]:
            st.warning(w)

        c1, c2 = st.columns(2, gap="large")
        with c1:
            show('<div class="h3">Where this patient sits</div>')
            h = hist_df(art["test_scores"])
            bars = alt.Chart(h).mark_bar(opacity=.8).encode(
                x=alt.X("lo:Q", title="Model score", scale=alt.Scale(domain=[0, 1])), x2="hi:Q",
                y=alt.Y("n:Q", title="Patients"),
                color=alt.Color("group:N", title=None,
                                scale=alt.Scale(domain=["Had disease", "No disease"], range=[AMBER, BLUE])))
            thr_rule = alt.Chart(pd.DataFrame({"x": [THR]})).mark_rule(
                color=INK, strokeDash=[5, 4], size=2).encode(x="x:Q")
            me = alt.Chart(pd.DataFrame({"x": [res["score"]]})).mark_rule(color=RED, size=4).encode(x="x:Q")
            st.altair_chart(polish(alt.layer(bars, thr_rule, me).properties(height=260)))
            show('<p class="fine">Dashed line: flag threshold. Red line: this patient. '
                 'The two groups overlap, which is why some flags are wrong.</p>')
        with c2:
            contrib = hc.explain(inputs, art)
            if contrib:
                show('<div class="h3">What pushed the score</div>')
                df = pd.DataFrame({"factor": [f"{hc.LABELS[f].split(' (')[0]}: {fmt_val(f, inputs[f])}" for f in contrib],
                                   "effect": list(contrib.values())})
                df["direction"] = np.where(df["effect"] > 0, "Raises score", "Lowers score")
                order = df.reindex(df["effect"].abs().sort_values(ascending=False).index)["factor"].tolist()
                chart = alt.Chart(df).mark_bar(cornerRadiusEnd=3).encode(
                    x=alt.X("effect:Q", title="Versus an average training patient"),
                    y=alt.Y("factor:N", sort=order, title=None),
                    color=alt.Color("direction:N", title=None,
                                    scale=alt.Scale(domain=["Raises score", "Lowers score"], range=[AMBER, BLUE])),
                    tooltip=["factor", alt.Tooltip("effect:Q", format=".2f", title="effect")]).properties(height=260)
                st.altair_chart(polish(chart))
                show('<p class="fine">Describes how the model weighs each value, not the cause of anyone\'s condition.</p>')
    else:
        for w in res.get("warnings", []):
            st.warning(w)

    with st.expander("Enter or edit values yourself"):
        a, b, c = st.columns(3)
        with a: field("age")
        with b: field("sex")
        with c: field("cp")
        a, b, c = st.columns(3)
        with a: field("trestbps")
        with b: field("chol")
        with c: field("fbs")
        a, b, c, d = st.columns(4)
        with a: field("restecg")
        with b: field("thalach")
        with c: field("exang")
        with d: field("oldpeak")


# ================================================================== SCORE A FILE
def page_batch():
    header("Score a file", "Upload a patient list. Each row gets a score and flag, or a clear reason it could not be scored.")
    sample = art["sample"]
    template = pd.DataFrame(columns=["patient_id"] + hc.FEATURES + ["actual_disease"])

    with st.container(border=True):
        st.markdown("**1. Choose your data**")
        up = st.file_uploader("CSV file", type=["csv"], label_visibility="collapsed")
        a, b, c = st.columns([1, 1, 2])
        a.download_button("Get the template", template.to_csv(index=False), "secondlook_template.csv", "text/csv")
        b.download_button("Get the demo file", sample.to_csv(index=False), "secondlook_demo.csv", "text/csv")
        c.checkbox("Use the demo file instead (includes a few problem rows on purpose)", key="use_demo")
        with st.expander("Which columns are needed?"):
            st.markdown(
                "Required: age, sex (1 male, 0 female, or M/F), cp (1 to 4), trestbps, chol, fbs (0/1), "
                "restecg (0 to 2), thalach, exang (0/1), oldpeak.\n\n"
                "Optional: patient_id, and actual_disease (0/1) if you want performance figures. "
                "Blank cells count as missing. Up to 2,000 rows.")

    raw = None
    if up is not None:
        try:
            raw = pd.read_csv(up)
        except Exception as e:
            st.error(f"That file could not be read: {e}")
    elif st.session_state["use_demo"]:
        raw = sample
    if raw is None:
        st.info("Upload a file or tick the demo option to see results.")
        return

    cols = [str(c).strip().lower() for c in raw.columns]
    absent = [f for f in hc.FEATURES if f not in cols]
    if absent:
        st.error("These required columns are missing: " + ", ".join(absent))
        return
    if len(raw) > 2000:
        st.error("Please keep files to 2,000 rows or fewer.")
        return

    out = hc.batch_assess(raw, art)
    n, n_sc = len(out), int((out["status"] == "Scored").sum())
    n_flag = int((out["decision"] == "Flag for work-up").sum())
    show('<div class="h2">2. Results</div>')
    grid(5, [kpi("Rows", n), kpi("Scored", n_sc),
             kpi("Flagged", n_flag, f"{n_flag / max(n_sc, 1):.0%} of scored"),
             kpi("Incomplete", int((out["status"] == "Incomplete").sum()), "missing values"),
             kpi("Rejected", int((out["status"] == "Invalid entry").sum()), "impossible values")])

    f1, f2 = st.columns([3, 1])
    shown = f1.multiselect("Show", ["Scored", "Incomplete", "Invalid entry"],
                           default=["Scored", "Incomplete", "Invalid entry"])
    only_flag = f2.checkbox("Flagged only")
    view = out[out["status"].isin(shown)]
    if only_flag:
        view = view[view["decision"] == "Flag for work-up"]
    view = view.sort_values("score", ascending=False, na_position="last")
    st.dataframe(view, hide_index=True, column_config={
        "score": st.column_config.ProgressColumn("score", min_value=0.0, max_value=1.0, format="%.2f")})
    st.download_button("Download results", out.to_csv(index=False), "secondlook_results.csv", "text/csv")

    scored = out[out["status"] == "Scored"]
    if len(scored):
        hist = alt.Chart(scored).mark_bar(color=TEAL, opacity=.85).encode(
            x=alt.X("score:Q", bin=alt.Bin(maxbins=20), title="Score"), y=alt.Y("count():Q", title="Patients"))
        rule = alt.Chart(pd.DataFrame({"t": [THR]})).mark_rule(color=AMBER, strokeWidth=3).encode(x="t:Q")
        st.altair_chart(polish((hist + rule).properties(height=220, title="Score distribution (orange line is the flag threshold)")))

    if "actual_disease" in out.columns:
        lab = scored.dropna(subset=["actual_disease"])
        if len(lab) and lab["actual_disease"].isin([0, 1]).all():
            y = lab["actual_disease"].astype(int)
            p = (lab["decision"] == "Flag for work-up").astype(int)
            tp = int(((p == 1) & (y == 1)).sum()); fn = int(((p == 0) & (y == 1)).sum())
            fp = int(((p == 1) & (y == 0)).sum()); tn = int(((p == 0) & (y == 0)).sum())
            show('<div class="h2">Performance on rows that include outcomes</div>')
            grid(4, [kpi("Recall", f"{tp / max(tp + fn, 1):.0%}"), kpi("Specificity", f"{tn / max(tn + fp, 1):.0%}"),
                     kpi("Precision", f"{tp / max(tp + fp, 1):.0%}"), kpi("Cases missed", fn)])
            st.dataframe(pd.DataFrame([[tn, fp], [fn, tp]], columns=["Not flagged", "Flagged"],
                                      index=["Actually no disease", "Actually disease"]))
            st.caption("The final model was trained on all development records, including those in the demo "
                       "file, so these figures look better than they would on new patients.")


# ================================================================== CHOOSE A THRESHOLD
def page_ops():
    header("Choose a threshold", "A lower threshold catches more true cases and raises more false alarms. "
                                  "See what each setting means for your patients.")
    ts = art["test_scores"]
    curve = hc.threshold_curve(ts["y"], ts["score"])

    with st.container(border=True):
        a, b = st.columns(2, gap="large")
        with a:
            thr = st.slider("Flag threshold", 0.05, 0.95, step=0.01, key="ops_thr")
            n_pat = st.number_input("Patients screened", min_value=100, max_value=1_000_000, step=100, key="ops_n")
        with b:
            prev = st.slider("Share of your patients with heart disease", 1, 80, step=1, format="%d%%",
                             key="ops_prev", help="The training data is 55% disease. Use the rate you expect in practice.") / 100
            ratio = st.slider("One missed case is as costly as this many unnecessary work-ups", 1, 50, key="ops_ratio")

    sel = hc.threshold_curve(ts["y"], ts["score"], grid=[thr]).iloc[0]
    pn = hc.per_n(sel["recall"], sel["specificity"], prev, int(n_pat))
    show('<div class="h2">What this setting means</div>')
    grid(5, [kpi("Cases caught", f"{sel['recall']:.0%}", "recall"),
             kpi("Healthy not flagged", f"{sel['specificity']:.0%}", "specificity"),
             kpi("Patients flagged", f"{pn['flagged']:.0f}", f"{pn['flagged'] / n_pat:.0%} of those screened"),
             kpi("Cases missed", f"{pn['fn']:.0f}", "disease present, no flag"),
             kpi("False alarms", f"{pn['fp']:.0f}", f"{(1 - pn['ppv']) * 100:.0f}% of flags" if pn["flagged"] else "")])

    long = curve.melt("threshold", ["recall", "specificity"], "measure", "value")
    long["measure"] = long["measure"].map({"recall": "Cases caught", "specificity": "Healthy not flagged"})
    lines = alt.Chart(long).mark_line(strokeWidth=2.5).encode(
        x=alt.X("threshold:Q", title="Flag threshold"),
        y=alt.Y("value:Q", title=None, scale=alt.Scale(domain=[0, 1.04], nice=False), axis=alt.Axis(format="%", values=[0, .25, .5, .75, 1])),
        color=alt.Color("measure:N", scale=alt.Scale(range=[AMBER, BLUE]), title=None))
    rule = alt.Chart(pd.DataFrame({"t": [thr]})).mark_rule(color=INK, strokeDash=[5, 4]).encode(x="t:Q")
    cost = curve[curve["threshold"] <= 0.85].copy()
    cost["cost"] = [hc.per_n(r, s, prev, int(n_pat))["fn"] * ratio + hc.per_n(r, s, prev, int(n_pat))["fp"]
                    for r, s in zip(cost["recall"], cost["specificity"])]
    best_t = float(cost.loc[cost["cost"].idxmin(), "threshold"])
    area = alt.Chart(cost).mark_area(color=TEAL, opacity=.25, line={"color": TEAL, "strokeWidth": 2.5}).encode(
        x=alt.X("threshold:Q", title="Flag threshold"), y=alt.Y("cost:Q", title="Cost in work-up equivalents"))
    show('<div class="h2">Trade-off by threshold</div>')
    a, b = st.columns(2, gap="large")
    a.altair_chart(polish((lines + rule).properties(height=280, title="Cases caught and healthy patients not flagged")))
    b.altair_chart(polish((area + rule).properties(height=280, title=f"Expected cost per {int(n_pat):,} patients")))
    st.markdown(f"With these assumptions the lowest cost is near a threshold of **{best_t:.2f}**. "
                f"The deployed setting is **{THR:.2f}**. The cost ratio is your judgement, not something the model produces. "
                f"Estimates come from {len(ts)} test patients, so treat them as a guide.")


# ================================================================== MODEL DETAILS
def page_model():
    header("Model details", "What the model is, how it was chosen, and where it should not be trusted.")
    grid(4, [kpi("Model", model["name"].replace("_", " ").capitalize(),
                 "trained on real records" if not model["augmented"] else "real plus synthetic"),
             kpi("Target", "Heart disease", "present vs. absent"),
             kpi("Flag threshold", f"{THR:.2f}", f"set for about {int(metrics['target_recall'] * 100)}% recall"),
             kpi("Inputs", len(hc.FEATURES), "routine intake values")])

    show('<div class="h2">Models compared</div>')
    rows = [{"Model": r["model"].replace("_", " "), "Trained on": r["training"].replace("_", " "),
             "CV PR-AUC": r["cv_pr_auc"], "Recall": r["test"]["recall"], "Specificity": r["test"]["specificity"],
             "Precision": r["test"]["precision"], "ROC-AUC": r["test"]["roc_auc"],
             "In use": "Yes" if key == metrics["deployed"] else ""} for key, r in metrics["results"].items()]
    st.dataframe(pd.DataFrame(rows), hide_index=True)
    st.caption("Recall, specificity, precision and ROC-AUC are from the held-out test set. The six options perform "
               "about the same, and adding synthetic training rows made no real difference because they are "
               "resampled from patients already in the data. The model in use was refit on all records.")

    show('<div class="h2">Who is in the training data</div>')
    a, b = st.columns(2, gap="large")
    cohort = pd.DataFrame(stats["cohorts"]).T.rename(columns={
        "n": "Patients", "age_min": "Min age", "age_mean": "Mean age", "age_max": "Max age",
        "pct_female": "% female", "pct_disease": "% disease", "pct_chol_missing": "% no cholesterol"})
    a.dataframe(cohort)
    ages = pd.concat([pd.DataFrame({"age": v, "Sex": "Female" if k == "0" else "Male"})
                      for k, v in stats["ages_by_sex"].items()])
    b.altair_chart(polish(alt.Chart(ages).mark_bar().encode(
        x=alt.X("age:Q", bin=alt.Bin(step=5), title="Age"), y=alt.Y("count():Q", title="Patients"),
        color=alt.Color("Sex:N", scale=alt.Scale(range=[AMBER, BLUE]), title=None)).properties(height=230)))

    show('<div class="h2">Use and limits</div>')
    grid(2, [
        card("Intended use", "<ul><li>Helps staff decide who is looked at first for cardiac work-up</li>"
             "<li>Used by trained staff, with a clinician making every decision</li>"
             "<li>Pilot version. It has not been cleared or approved as a medical device</li></ul>"),
        card("Known limits", "<ul>"
             f"<li>{stats['n_total']} patients from four hospitals, recorded decades ago</li>"
             "<li>Few women and few patients under 40. The app warns when a patient falls in a thin area</li>"
             "<li>Cholesterol and blood pressure recorded as 0 were treated as missing</li>"
             "<li>ca, thal and slope were left out because most records lack them</li>"
             "<li>Scores are not probabilities, and no outside validation has been done</li></ul>")])


{"Overview": page_overview, "Assess a patient": page_patient, "Score a file": page_batch,
 "Choose a threshold": page_ops, "Model details": page_model}[page]()
PYEOF
[ -f heart_core.py ] && cp heart_core.py heart_core.py.bak
cat > heart_core.py <<'PYEOF'
"""Shared logic: data loading, cleaning, augmentation, input validation, scoring."""
from __future__ import annotations

import json
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).parent
DATA_CACHE = ROOT / "data" / "uci_heart_combined.csv"
ARTIFACT_DIR = ROOT / "artifacts"

BASE = "https://archive.ics.uci.edu/ml/machine-learning-databases/heart-disease/"
URLS = {
    "cleveland": BASE + "processed.cleveland.data",
    "hungarian": BASE + "processed.hungarian.data",
    "switzerland": BASE + "processed.switzerland.data",
    "va": BASE + "processed.va.data",
}
ALL_COLUMNS = [
    "age", "sex", "cp", "trestbps", "chol", "fbs", "restecg",
    "thalach", "exang", "oldpeak", "slope", "ca", "thal", "num",
]

# ca, thal and slope are dropped: they need specialised tests and are missing in
# roughly 66%, 53% and 34% of records, so a user could rarely supply them.
FEATURES = ["age", "sex", "cp", "trestbps", "chol", "fbs",
            "restecg", "thalach", "exang", "oldpeak"]
NUMERIC = ["age", "trestbps", "chol", "thalach", "oldpeak"]
CATEGORICAL = ["sex", "cp", "fbs", "restecg", "exang"]

LABELS = {
    "age": "Age (years)", "sex": "Sex", "cp": "Chest pain type",
    "trestbps": "Resting blood pressure (mm Hg)",
    "chol": "Serum cholesterol (mg/dL)", "fbs": "Fasting blood sugar > 120 mg/dL",
    "restecg": "Resting ECG result", "thalach": "Maximum heart rate achieved (bpm)",
    "exang": "Exercise-induced angina", "oldpeak": "ST depression during exercise",
}
CHOICES = {
    "sex": {0: "Female", 1: "Male"},
    "cp": {1: "Typical angina", 2: "Atypical angina",
           3: "Non-anginal pain", 4: "Asymptomatic"},
    "fbs": {0: "No", 1: "Yes"},
    "restecg": {0: "Normal", 1: "ST-T wave abnormality",
                2: "Left ventricular hypertrophy"},
    "exang": {0: "No", 1: "Yes"},
}
# Values outside these limits are rejected as implausible entries.
HARD_LIMITS = {
    "age": (18, 110), "trestbps": (60, 260), "chol": (80, 700),
    "thalach": (50, 230), "oldpeak": (-3.0, 8.0),
}
MIN_SIMILAR = 30  # fewer similar training patients than this -> warn


def load_uci(csv_path: str | Path | None = None) -> pd.DataFrame:
    """Load the four UCI cohorts (local CSV if present, otherwise download)."""
    path = Path(csv_path) if csv_path else DATA_CACHE
    if path.exists():
        return pd.read_csv(path)
    parts = []
    for source, url in URLS.items():
        part = pd.read_csv(url, header=None, names=ALL_COLUMNS,
                           na_values="?", skipinitialspace=True)
        part["source"] = source
        parts.append(part)
    data = pd.concat(parts, ignore_index=True)
    DATA_CACHE.parent.mkdir(exist_ok=True)
    data.to_csv(DATA_CACHE, index=False)
    return data


def clean(data: pd.DataFrame) -> pd.DataFrame:
    """Numeric coercion; impossible zeros are really missing values."""
    df = data.copy()
    for col in ALL_COLUMNS:
        df[col] = pd.to_numeric(df[col], errors="coerce")
    df = df.dropna(subset=["num"]).copy()
    df["num"] = df["num"].round().astype(int)
    # Cholesterol 0 / resting BP 0 appear in the raw files; they mean "not recorded".
    df.loc[df["chol"] <= 0, "chol"] = np.nan
    df.loc[df["trestbps"] <= 0, "trestbps"] = np.nan
    df["target"] = (df["num"] > 0).astype("int8")
    return df.reset_index(drop=True)


def augment(train_df: pd.DataFrame, n_total: int, seed: int = 42,
            noise_fraction: float = 0.02) -> pd.DataFrame:
    """Smoothed bootstrap built from training rows only (never from test rows)."""
    rng = np.random.default_rng(seed)
    n_new = max(0, n_total - len(train_df))
    if n_new == 0:
        return train_df.copy()
    probs = train_df["num"].value_counts(normalize=True).sort_index()
    raw = probs * n_new
    quotas = np.floor(raw).astype(int)
    for label in (raw - quotas).sort_values(ascending=False).index[: n_new - int(quotas.sum())]:
        quotas.loc[label] += 1
    parts = []
    for label, n_rows in quotas.items():
        pool = train_df[train_df["num"] == label]
        block = pool.iloc[rng.integers(0, len(pool), int(n_rows))].copy().reset_index(drop=True)
        for col in NUMERIC:
            sd = pool[col].std()
            ok = block[col].notna()
            if pd.notna(sd) and sd > 0 and ok.any():
                block.loc[ok, col] += rng.normal(0, noise_fraction * sd, int(ok.sum()))
                block[col] = block[col].clip(pool[col].min(), pool[col].max())
        for col in ["age", "trestbps", "chol", "thalach"]:
            block[col] = block[col].round()
        block["oldpeak"] = block["oldpeak"].round(1)
        parts.append(block)
    return pd.concat([train_df, *parts], ignore_index=True)


# ---------------------------------------------------------------- dataset stats
def build_stats(df: pd.DataFrame) -> dict:
    stats = {"n_total": int(len(df)), "cohorts": {}, "feature_range": {}, "ages_by_sex": {}}
    for source, g in df.groupby("source"):
        stats["cohorts"][source] = {
            "n": int(len(g)),
            "age_min": float(g["age"].min()), "age_mean": round(float(g["age"].mean()), 1),
            "age_max": float(g["age"].max()),
            "pct_female": round(float((g["sex"] == 0).mean() * 100), 1),
            "pct_disease": round(float(g["target"].mean() * 100), 1),
            "pct_chol_missing": round(float(g["chol"].isna().mean() * 100), 1),
        }
    for col in NUMERIC:
        stats["feature_range"][col] = [float(df[col].min()), float(df[col].max())]
    for sex in (0, 1):
        stats["ages_by_sex"][str(sex)] = df.loc[df["sex"] == sex, "age"].dropna().tolist()
    stats["ages_by_cohort"] = {
        source: {str(sex): g.loc[g["sex"] == sex, "age"].dropna().tolist() for sex in (0, 1)}
        for source, g in df.groupby("source")}
    return stats


def similar_count(age: float, sex: int, stats: dict, window: int = 5) -> int:
    ages = np.array(stats["ages_by_sex"][str(int(sex))])
    return int((np.abs(ages - age) <= window).sum())


# ---------------------------------------------------------------- inputs
def validate(inputs: dict, stats: dict) -> dict:
    """Check one record. Returns missing fields, blocking errors and soft warnings."""
    out = {"missing": [], "errors": [], "warnings": []}

    for f in FEATURES:
        v = inputs.get(f)
        if v is None or (isinstance(v, float) and np.isnan(v)):
            out["missing"].append(f)

    def val(f):
        v = inputs.get(f)
        return None if f in out["missing"] else v

    for f, (lo, hi) in HARD_LIMITS.items():
        v = val(f)
        if v is None:
            continue
        if f == "chol" and v <= 0:
            out["errors"].append("Cholesterol of 0 is not a real measurement. "
                                 "Mark it as 'not available' instead.")
        elif not lo <= v <= hi:
            out["errors"].append(f"{LABELS[f]}: {v:g} is outside the plausible range {lo}-{hi}.")
    for f, options in CHOICES.items():
        v = val(f)
        if v is not None and int(v) not in options:
            out["errors"].append(f"{LABELS[f]}: unrecognised value {v}.")

    age, sex = val("age"), val("sex")
    if not out["errors"]:
        if age is not None:
            lo, hi = stats["feature_range"]["age"]
            if age < lo or age > hi:
                out["warnings"].append(
                    f"Age {age:g} is outside the ages in the training data ({lo:g}-{hi:g}). "
                    "The model has not seen patients like this; treat any output as unreliable.")
            elif sex is not None:
                n = similar_count(age, sex, stats)
                if n < MIN_SIMILAR:
                    out["warnings"].append(
                        f"Only {n} training patients are the same sex and within 5 years of this age. "
                        "The score is less reliable for under-represented groups.")
        for f in ("trestbps", "chol", "thalach", "oldpeak"):
            v = val(f)
            if v is None:
                continue
            lo, hi = stats["feature_range"][f]
            if v < lo or v > hi:
                out["warnings"].append(
                    f"{LABELS[f]} = {v:g} is outside the range seen in training "
                    f"({lo:g}-{hi:g}); the model has little basis for this value.")
        if age is not None and val("thalach") is not None and inputs["thalach"] > 1.15 * (220 - age):
            out["warnings"].append("Maximum heart rate is well above the age-predicted "
                                   "maximum (220 - age). Please re-check it.")
    return out


def assess(inputs: dict, artifacts: dict) -> dict:
    """Validate one record and score it only if it is complete and valid."""
    out = validate(inputs, artifacts["stats"])
    out["scored"] = False
    if out["missing"] or out["errors"]:
        return out
    row = pd.DataFrame([{f: float(inputs[f]) for f in FEATURES}])
    score = float(artifacts["model"]["pipeline"].predict_proba(row)[0, 1])
    out.update(scored=True, score=score, threshold=artifacts["model"]["threshold"],
               flagged=score >= artifacts["model"]["threshold"])
    return out


SEX_WORDS = {"m": 1, "male": 1, "f": 0, "female": 0}


def batch_assess(df: pd.DataFrame, artifacts: dict) -> pd.DataFrame:
    """Score a table of patients; every row gets a status and an explanation."""
    stats, thr = artifacts["stats"], artifacts["model"]["threshold"]
    work = df.copy()
    work.columns = [str(c).strip().lower() for c in work.columns]
    if "sex" in work.columns and work["sex"].dtype == object:
        work["sex"] = work["sex"].astype(str).str.strip().str.lower().map(SEX_WORDS)
    for f in FEATURES:
        work[f] = pd.to_numeric(work[f], errors="coerce")

    ids = work["patient_id"] if "patient_id" in work.columns else pd.Series(range(1, len(work) + 1))
    rows, valid_idx = [], []
    for i, rec in enumerate(work[FEATURES].to_dict("records")):
        res = validate({k: (None if pd.isna(v) else v) for k, v in rec.items()}, stats)
        if res["missing"]:
            status, issues = "Incomplete", "Missing: " + ", ".join(LABELS[m] for m in res["missing"])
        elif res["errors"]:
            status, issues = "Invalid entry", " | ".join(res["errors"])
        else:
            status, issues = "Scored", ""
            valid_idx.append(i)
        rows.append({"patient_id": ids.iloc[i], "status": status, "decision": "-", "score": np.nan,
                     "issues": issues, "caution": " | ".join(res["warnings"])})
    res_df = pd.DataFrame(rows)
    if valid_idx:
        scores = artifacts["model"]["pipeline"].predict_proba(work.iloc[valid_idx][FEATURES])[:, 1]
        res_df.loc[valid_idx, "score"] = scores
        res_df.loc[valid_idx, "decision"] = np.where(scores >= thr, "Flag for work-up", "Not flagged")
    for opt in ("actual_disease",):
        if opt in work.columns:
            res_df[opt] = pd.to_numeric(work[opt], errors="coerce")
    return pd.concat([res_df, work[FEATURES].reset_index(drop=True)], axis=1)


def explain(inputs: dict, artifacts: dict):
    """Per-feature push on the score versus an average training patient (linear models only)."""
    m = artifacts["model"]
    clf = m["pipeline"].named_steps["clf"]
    bg = m.get("background")
    if bg is None or not hasattr(clf, "coef_"):
        return None
    pre = m["pipeline"].named_steps["pre"]
    X = pre.transform(pd.DataFrame([{f: float(inputs[f]) for f in FEATURES}]))
    X = X.toarray() if hasattr(X, "toarray") else np.asarray(X)
    contrib = clf.coef_[0] * (X[0] - np.asarray(bg))
    agg: dict = {}
    for name, c in zip(pre.get_feature_names_out(), contrib):
        base = name.split("__", 1)[1]
        feat = base if base in FEATURES else base.rsplit("_", 1)[0]
        agg[feat] = agg.get(feat, 0.0) + float(c)
    return agg


def threshold_curve(y, s, grid=None) -> pd.DataFrame:
    y, s = np.asarray(y), np.asarray(s)
    rows = []
    for t in (np.linspace(0.02, 0.98, 97) if grid is None else grid):
        pred = s >= t
        tp = int((pred & (y == 1)).sum()); fn = int((~pred & (y == 1)).sum())
        fp = int((pred & (y == 0)).sum()); tn = int((~pred & (y == 0)).sum())
        rows.append({"threshold": float(t), "recall": tp / max(tp + fn, 1),
                     "specificity": tn / max(tn + fp, 1)})
    return pd.DataFrame(rows)


def per_n(recall: float, spec: float, prevalence: float, n: int = 1000) -> dict:
    pos = n * prevalence
    neg = n - pos
    tp = recall * pos
    fp = (1 - spec) * neg
    flagged = tp + fp
    return {"tp": tp, "fn": pos - tp, "fp": fp, "tn": neg - fp, "flagged": flagged,
            "ppv": tp / flagged if flagged else float("nan")}


REQUIRED_ARTIFACTS = ["model.joblib", "stats.json", "metrics.json",
                      "test_scores.csv", "sample_patients.csv", "examples.json"]


def artifacts_ready() -> bool:
    if not all((ARTIFACT_DIR / f).exists() for f in REQUIRED_ARTIFACTS):
        return False
    import joblib
    stats = json.loads((ARTIFACT_DIR / "stats.json").read_text())
    return ("background" in joblib.load(ARTIFACT_DIR / "model.joblib")
            and "ages_by_cohort" in stats)


def load_artifacts() -> dict:
    import joblib
    return {
        "model": joblib.load(ARTIFACT_DIR / "model.joblib"),
        "stats": json.loads((ARTIFACT_DIR / "stats.json").read_text()),
        "metrics": json.loads((ARTIFACT_DIR / "metrics.json").read_text()),
        "test_scores": pd.read_csv(ARTIFACT_DIR / "test_scores.csv"),
        "sample": pd.read_csv(ARTIFACT_DIR / "sample_patients.csv"),
        "examples": json.loads((ARTIFACT_DIR / "examples.json").read_text()),
    }
PYEOF
[ -f train.py ] && cp train.py train.py.bak
cat > train.py <<'PYEOF'
"""Train, compare real-only vs augmented training, and save the app artifacts.

Usage:  python train.py [--csv path/to/combined.csv]
"""
import argparse
import json

import joblib
import numpy as np
import pandas as pd
from sklearn.compose import ColumnTransformer
from sklearn.ensemble import RandomForestClassifier
from sklearn.impute import SimpleImputer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (average_precision_score, confusion_matrix,
                             f1_score, precision_score, recall_score, roc_auc_score)
from sklearn.model_selection import StratifiedKFold, train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler

import heart_core as hc

try:
    from xgboost import XGBClassifier
except ImportError:  # xgboost is optional locally
    XGBClassifier = None

SEED = 42
N_AUGMENTED = 10_000
TARGET_RECALL = 0.90


def make_pipeline(name: str) -> Pipeline:
    pre = ColumnTransformer([
        ("num", Pipeline([("imp", SimpleImputer(strategy="median")),
                          ("sc", StandardScaler())]), hc.NUMERIC),
        ("cat", Pipeline([("imp", SimpleImputer(strategy="most_frequent")),
                          ("oh", OneHotEncoder(handle_unknown="ignore"))]), hc.CATEGORICAL),
    ])
    if name == "logistic_regression":
        clf = LogisticRegression(max_iter=2000, class_weight="balanced")
    elif name == "random_forest":
        clf = RandomForestClassifier(n_estimators=300, min_samples_leaf=3,
                                     class_weight="balanced_subsample",
                                     n_jobs=-1, random_state=SEED)
    elif name == "xgboost":
        clf = XGBClassifier(n_estimators=300, max_depth=3, learning_rate=0.05,
                            subsample=0.8, colsample_bytree=0.8,
                            eval_metric="logloss", random_state=SEED)
    else:
        raise ValueError(name)
    return Pipeline([("pre", pre), ("clf", clf)])


def fit(name, train_df, augmented):
    data = hc.augment(train_df, N_AUGMENTED, SEED) if augmented else train_df
    pipe = make_pipeline(name)
    pipe.fit(data[hc.FEATURES], data["target"])
    return pipe


def oof_scores(name, train_df, augmented):
    """Out-of-fold scores on REAL training rows; augmentation happens inside each fold."""
    scores = np.zeros(len(train_df))
    skf = StratifiedKFold(5, shuffle=True, random_state=SEED)
    for tr, va in skf.split(train_df, train_df["num"]):
        pipe = fit(name, train_df.iloc[tr].reset_index(drop=True), augmented)
        scores[va] = pipe.predict_proba(train_df.iloc[va][hc.FEATURES])[:, 1]
    return scores


def threshold_for_recall(y, scores, target=TARGET_RECALL):
    """Highest threshold that still reaches the target recall on out-of-fold scores."""
    for t in np.unique(np.round(scores, 4))[::-1]:
        if recall_score(y, scores >= t) >= target:
            return float(t)
    return 0.0


def metrics_at(y, scores, t):
    pred = scores >= t
    tn, fp, fn, tp = confusion_matrix(y, pred, labels=[0, 1]).ravel()
    return {
        "threshold": round(float(t), 4),
        "recall": round(float(recall_score(y, pred)), 3),
        "specificity": round(float(tn / (tn + fp)), 3),
        "precision": round(float(precision_score(y, pred, zero_division=0)), 3),
        "f1": round(float(f1_score(y, pred)), 3),
        "roc_auc": round(float(roc_auc_score(y, scores)), 3),
        "pr_auc": round(float(average_precision_score(y, scores)), 3),
        "tn": int(tn), "fp": int(fp), "fn": int(fn), "tp": int(tp),
    }


def pick_examples(df, test, final, thr):
    """Real patients that show what a hit, a miss and a false alarm look like (deployed model's own output)."""
    cand = test.dropna(subset=hc.FEATURES).copy()
    cand["score"] = final.predict_proba(cand[hc.FEATURES])[:, 1]
    flag = cand["score"] >= thr
    ill = cand["target"] == 1
    groups = {"hit": flag & ill, "correct": ~flag & ~ill, "miss": ~flag & ill, "false_alarm": flag & ~ill}
    out = []
    for kind, mask in groups.items():
        pool = cand[mask].sort_values("score")
        if pool.empty:
            continue
        row = pool.iloc[len(pool) // 2]
        out.append({"kind": kind, "features": {f: float(row[f]) for f in hc.FEATURES}, "num": int(row["num"]),
                    "source": str(row["source"]), "score": float(row["score"])})
    stats = hc.build_stats(df)
    full = df.dropna(subset=hc.FEATURES)
    n_sim = [hc.similar_count(a, s, stats) for a, s in zip(full["age"], full["sex"])]
    i = int(np.argmin(n_sim))
    row = full.iloc[i]
    out.append({"kind": "thin", "features": {f: float(row[f]) for f in hc.FEATURES}, "num": int(row["num"]),
                "source": str(row["source"]), "n_similar": int(n_sim[i]),
                "score": float(final.predict_proba(full.iloc[[i]][hc.FEATURES])[0, 1])})
    return out


def make_sample(test: pd.DataFrame) -> pd.DataFrame:
    """Demo batch file: real held-out rows plus a few deliberately problematic records."""
    keep = hc.FEATURES + ["target"]
    complete = test.dropna(subset=hc.FEATURES)
    incomplete = test[test[hc.FEATURES].isna().any(axis=1)]
    parts = [complete.sample(min(36, len(complete)), random_state=SEED)[keep],
             incomplete.head(2)[keep]]
    base = complete.iloc[0][keep].copy()
    for change in ({"chol": 0.0}, {"age": 22.0}, {"age": 150.0}):
        row = base.copy()
        row["target"] = np.nan
        for k, v in change.items():
            row[k] = v
        parts.append(row.to_frame().T)
    sample = pd.concat(parts, ignore_index=True).rename(columns={"target": "actual_disease"})
    sample.insert(0, "patient_id", [f"P{i:03d}" for i in range(1, len(sample) + 1)])
    return sample


def main(csv=None):
    df = hc.clean(hc.load_uci(csv))
    train, test = train_test_split(df, test_size=0.2, random_state=SEED,
                                   stratify=df["num"])
    train, test = train.reset_index(drop=True), test.reset_index(drop=True)

    names = ["logistic_regression", "random_forest"]
    if XGBClassifier is not None:
        names.append("xgboost")

    results, store = {}, {}
    for name in names:
        for augmented in (False, True):
            key = f"{name}|{'augmented' if augmented else 'real_only'}"
            oof = oof_scores(name, train, augmented)
            t = threshold_for_recall(train["target"], oof)
            pipe = fit(name, train, augmented)
            test_scores = pipe.predict_proba(test[hc.FEATURES])[:, 1]
            store[key] = test_scores
            results[key] = {
                "model": name, "training": "augmented" if augmented else "real_only",
                "cv_pr_auc": round(float(average_precision_score(train["target"], oof)), 3),
                "threshold": t,
                "test": metrics_at(test["target"], test_scores, t),
            }
            print(key, results[key]["cv_pr_auc"], results[key]["test"]["recall"])

    # Deployed configuration is chosen with training-set CV only, never the test set.
    best = max(results, key=lambda k: results[k]["cv_pr_auc"])
    name, aug = results[best]["model"], results[best]["training"] == "augmented"

    # Final model: refit on ALL real records; the threshold comes from the CV step.
    full = df.reset_index(drop=True)
    final = fit(name, full, aug)
    hc.ARTIFACT_DIR.mkdir(exist_ok=True)
    bg = final.named_steps["pre"].transform(full[hc.FEATURES])
    bg = np.asarray(bg.toarray() if hasattr(bg, "toarray") else bg).mean(axis=0)
    joblib.dump({"pipeline": final, "threshold": results[best]["threshold"],
                 "name": name, "augmented": aug, "features": hc.FEATURES,
                 "background": bg.tolist()},
                hc.ARTIFACT_DIR / "model.joblib")
    # Scores from the train-split model on the real held-out test set (operating-point explorer).
    pd.DataFrame({"y": test["target"].to_numpy(), "score": store[best]}).to_csv(
        hc.ARTIFACT_DIR / "test_scores.csv", index=False)
    make_sample(test).to_csv(hc.ARTIFACT_DIR / "sample_patients.csv", index=False)
    (hc.ARTIFACT_DIR / "examples.json").write_text(
        json.dumps(pick_examples(df, test, final, results[best]["threshold"]), indent=2))
    (hc.ARTIFACT_DIR / "stats.json").write_text(json.dumps(hc.build_stats(df)))
    (hc.ARTIFACT_DIR / "metrics.json").write_text(json.dumps({
        "deployed": best, "target_recall": TARGET_RECALL,
        "n_train": len(train), "n_test": len(test),
        "note": "Test metrics come from models fit on the training split only; "
                "the deployed model is refit on all real records.",
        "results": results}, indent=2))
    print("deployed:", best)


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--csv", default=None)
    main(ap.parse_args().csv)
PYEOF
echo "Updated app.py, heart_core.py, train.py."
echo "Next: re-run train.py with the env python (creates artifacts/examples.json), then commit and push."
