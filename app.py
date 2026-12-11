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
.ptitle {font-size: 1rem; font-weight: 700; color: %INK%; margin: 0 0 6px 0; display: flex; align-items: center; gap: 9px;}
.pi {width: 12px; height: 12px; border-radius: 4px; display: inline-block;}
.p1 {background: %TEAL%;} .p2 {background: %AMBER%;} .p3 {background: %BLUE%;}
.chips {display: flex; flex-wrap: wrap; gap: 6px; margin-top: 10px;}
.chip {background: #F0F3F7; border-radius: 20px; padding: 4px 11px; font-size: .74rem; font-weight: 600; color: %INK%;}
.chip i {font-style: normal; font-weight: 500; color: %SLATE%; margin-right: 3px;}
.chip.na {background: #FBE7E4; color: %RED%;}
.fact {background: #fff; border: 1px solid #E4EAF0; border-radius: 14px; padding: 18px 20px; border-top: 4px solid %TEAL%;}
.fact.hot {border-top-color: %RED%; background: #FFF8F7;}
.fi {font-size: 1.4rem; color: %TEAL%;} .fact.hot .fi {color: %RED%;}
.fact .ft {font-size: 1.08rem; font-weight: 700; color: %INK%; margin-top: 4px; line-height: 1.25;}
.fact .fd {font-size: .84rem; color: %SLATE%; margin-top: 2px;}
.paths {display: grid; grid-template-columns: 210px 1fr; gap: 18px; background: #fff; border: 1px solid #E4EAF0; border-radius: 16px; padding: 22px; margin: 14px 0;}
.pstart {background: %INK%; border-radius: 14px; color: #fff; text-align: center; padding: 22px 12px; display: flex; flex-direction: column; justify-content: center;}
.pfig {font-size: 2.6rem; color: #FF8A7A; line-height: 1;} .pl {font-size: .85rem; line-height: 1.45; margin-top: 10px; color: #DDE6EF;}
.planes {display: grid; gap: 12px;}
.lane {border-radius: 12px; padding: 14px 16px;}
.lane.bad {background: #FFF3F1; border: 1px solid #F3C9C3;} .lane.good {background: #E9F5F3; border: 1px solid #BFE0DB;}
.lh {font-size: .72rem; font-weight: 700; letter-spacing: 1.1px; text-transform: uppercase; color: %SLATE%;}
.lflow {display: flex; align-items: center; gap: 10px; margin: 8px 0 6px 0; flex-wrap: wrap;}
.node {background: #fff; border: 1px solid #D5DCE4; border-radius: 10px; padding: 8px 14px; font-size: .88rem; font-weight: 600; color: %INK%;}
.node.end.bad {background: %RED%; color: #fff; border-color: %RED%;} .node.end.good {background: %TEAL%; color: #fff; border-color: %TEAL%;}
.arr {font-size: 1.3rem; color: %SLATE%;}
.lf {font-size: .84rem; color: #3B4C5E;}
.quote2 {position: relative; background: %INK%; color: #fff; border-radius: 16px; padding: 28px 34px 22px 64px; margin: 6px 0 8px 0;}
.qm {position: absolute; left: 22px; top: 6px; font-size: 4.2rem; color: #2DD4BF; line-height: 1;}
.qt {font-size: 1.05rem; line-height: 1.65; color: #EAF0F6;} .qt b {color: #fff;}
.qt mark {background: rgba(250,204,21,.18); color: #FDE68A; padding: 1px 6px; border-radius: 5px;}
.qs {font-size: .7rem; letter-spacing: 1.3px; text-transform: uppercase; color: #8FA6BD; margin-top: 12px;}
.fact, .fact *, .paths, .paths *, .quote2, .quote2 *, .chips, .chips *, .ptitle {font-family: 'Inter', -apple-system, 'Segoe UI', sans-serif !important;}
@media (max-width: 800px) {.paths {grid-template-columns: 1fr;}}
.ptitle {display: flex; gap: 12px; align-items: center; margin-bottom: 6px;}
.pico {width: 38px; height: 38px; border-radius: 10px; background: #E3F3F1; display: flex; align-items: center; justify-content: center; font-size: 1.15rem;}
.ptitle b {display: block; color: %INK%; font-size: .98rem;} .ptitle i {font-style: normal; font-size: .76rem; color: %SLATE%;}
.legendbox div {font-size: .86rem; color: #2F4052; margin: 10px 0; display: flex; align-items: center; gap: 10px;}
.legendbox i {width: 14px; height: 14px; border-radius: 4px; display: inline-block; flex: none;}
.ptitle, .ptitle *, .legendbox, .legendbox * {font-family: 'Inter', -apple-system, 'Segoe UI', sans-serif !important;}
div[data-testid="stSlider"] [role="slider"] {background: %TEAL% !important;}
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
PROBLEM = """
<meta charset="utf-8">
<style>
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap');
*{box-sizing:border-box} body{margin:0;font-family:'Inter',-apple-system,'Segoe UI',sans-serif;color:#0F2740}
.wrap{display:grid;grid-template-columns:1fr 1.05fr;gap:22px;align-items:stretch}
.left{background:#0F2740;border-radius:18px;padding:30px 30px 26px;color:#fff;display:flex;flex-direction:column;justify-content:space-between}
.k{font-size:11px;letter-spacing:1.4px;font-weight:700;color:#5EEAD4}
h2{font-size:26px;line-height:1.22;margin:10px 0 0;letter-spacing:-.4px}
h2 em{font-style:normal;color:#FBBF24}
.steps{margin-top:22px;display:grid;gap:12px}
.s{display:flex;gap:12px;align-items:center;opacity:0;transform:translateX(-14px);animation:in .6s forwards}
.s:nth-child(2){animation-delay:.5s}.s:nth-child(3){animation-delay:1s}
.ic{flex:none;width:38px;height:38px;border-radius:10px;display:flex;align-items:center;justify-content:center;font-size:17px;background:rgba(255,255,255,.1)}
.s b{display:block;font-size:14px}.s span{font-size:12.5px;color:#A9BCD0}
@keyframes in{to{opacity:1;transform:none}}
.right{background:#fff;border:1px solid #E4EAF0;border-radius:18px;padding:18px 18px 12px;position:relative}
svg{width:100%;height:auto;display:block}
.beam{transform-origin:260px 215px;transform:rotate(0);animation:tilt 2s cubic-bezier(.3,1.4,.5,1) .6s forwards}
@keyframes tilt{to{transform:rotate(-9deg)}}
.pan{transform-origin:0px 215px;animation:un 2s cubic-bezier(.3,1.4,.5,1) .6s forwards}@keyframes un{to{transform:rotate(9deg)}}
.cap{font-size:12px;text-align:center;color:#5F6F81;margin-top:2px}
.cap b{color:#0F766E}
@media(prefers-reduced-motion:reduce){.s{animation:none;opacity:1;transform:none}.beam{animation:none;transform:rotate(-9deg)}.pan{animation:none;transform:rotate(9deg)}}
@media(max-width:760px){.wrap{grid-template-columns:1fr}}
</style>
<div class="wrap">
 <div class="left">
  <div><div class="k">THE PROBLEM</div>
  <h2>A sick patient who is cleared by mistake costs far more than <em>one extra check</em>.</h2>
  <div class="steps">
   <div class="s"><div class="ic">&#10084;</div><div><b>Leading cause of mortality</b><span>Cardiovascular disease</span></div></div>
   <div class="s"><div class="ic">&#9888;</div><div><b>No reliable early-risk tool</b><span>Clinicians lack data-driven support</span></div></div>
   <div class="s"><div class="ic">&#10003;</div><div><b>Our answer: flag, then review</b><span>Models tuned for recall, so high-risk patients reach a clinician</span></div></div>
  </div></div>
 </div>
 <div class="right">
  <svg viewBox="0 0 520 348" role="img" aria-label="Scale: a missed sick patient outweighs a false alarm">
   <polygon points="260,215 232,300 288,300" fill="#CBD5E1"/>
   <rect x="200" y="298" width="120" height="8" rx="4" fill="#94A3B8"/>
   <g class="beam">
    <rect x="60" y="208" width="400" height="14" rx="7" fill="#0F2740"/>
    <g transform="translate(120,0)"><g class="pan">
      <line x1="0" y1="215" x2="-44" y2="262" stroke="#94A3B8" stroke-width="2"/><line x1="0" y1="215" x2="44" y2="262" stroke="#94A3B8" stroke-width="2"/>
      <rect x="-56" y="262" width="112" height="10" rx="5" fill="#B42318"/>
      <circle cx="0" cy="238" r="26" fill="#FBE7E4" stroke="#B42318" stroke-width="3"/>
      <text x="0" y="246" text-anchor="middle" font-size="24" fill="#B42318">&#9829;</text>
    </g></g>
    <g transform="translate(400,0)"><g class="pan">
      <line x1="0" y1="215" x2="-44" y2="262" stroke="#94A3B8" stroke-width="2"/><line x1="0" y1="215" x2="44" y2="262" stroke="#94A3B8" stroke-width="2"/>
      <rect x="-56" y="262" width="112" height="10" rx="5" fill="#B45309"/>
      <circle cx="0" cy="248" r="12" fill="#FDF0DC" stroke="#B45309" stroke-width="3"/>
    </g></g>
   </g>
   <text x="105" y="318" text-anchor="middle" font-size="13" font-weight="700" fill="#B42318">Sick patient missed</text>
   <text x="105" y="335" text-anchor="middle" font-size="12" fill="#5F6F81">untreated risk, late diagnosis</text>
   <text x="420" y="318" text-anchor="middle" font-size="13" font-weight="700" fill="#B45309">Healthy patient flagged</text>
   <text x="420" y="335" text-anchor="middle" font-size="12" fill="#5F6F81">one more look by a clinician</text>
   <text x="260" y="95" text-anchor="middle" font-size="46" font-weight="700" fill="#0F766E">%RECALL%</text>
   <text x="260" y="120" text-anchor="middle" font-size="13" fill="#5F6F81">of true cases flagged in testing</text>
  </svg>
  <div class="cap">So the threshold <b>leans toward flagging</b>. That choice is what "prioritising recall" means.</div>
 </div>
</div>
"""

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

    # ---- business problem, shown as a visual
    section("The business problem", "Why a missed patient and a false alarm are not equal mistakes.")
    st.components.v1.html(PROBLEM.replace("%RECALL%", f"{recall:.0%}"), height=520)
    with st.expander("Read the full problem statement"):
        st.write("Cardiovascular disease remains a leading cause of mortality, and clinicians lack reliable, "
                 "data-driven tools to support early risk assessment, a gap that carries a high clinical cost when "
                 "a sick patient is missed. This project addresses that problem by training classification models "
                 "to predict the presence of heart disease from structured patient symptom data, prioritising "
                 "recall so that high-risk patients are flagged for further review rather than being incorrectly "
                 "cleared.")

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
        if f in SLIDERS:
            v = min(max(float(v), SLIDERS[f][0]), SLIDERS[f][1])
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


SLIDERS = {  # feature: (min, max, step, format) - wider than the plausible limits so bad entries can be tried
    "age": (10.0, 110.0, 1.0, "%.0f"), "trestbps": (40.0, 280.0, 1.0, "%.0f"), "chol": (0.0, 700.0, 1.0, "%.0f"),
    "thalach": (30.0, 240.0, 1.0, "%.0f"), "oldpeak": (-4.0, 9.0, 0.1, "%.1f"),
}
RANGE_HELP = {"age": "Plausible: 18 to 110", "trestbps": "Plausible: 60 to 260", "chol": "Plausible: 80 to 700",
              "thalach": "Plausible: 50 to 230", "oldpeak": "Plausible: -3 to 8"}


SLIDERS = {"age": (10.0, 110.0, 1.0, "%.0f"), "trestbps": (0.0, 280.0, 1.0, "%.0f"),
           "chol": (0.0, 800.0, 1.0, "%.0f"), "thalach": (0.0, 260.0, 1.0, "%.0f"),
           "oldpeak": (-4.0, 9.0, 0.1, "%.1f")}
HINTS = {"age": "adults 18+", "trestbps": "typical 90-180", "chol": "typical 120-400 (0 is not real)",
         "thalach": "typical 70-210", "oldpeak": "0 = no depression"}


def field(f):
    """One input: slider for numbers, buttons or a list for categories, plus a 'not available' switch."""
    off = bool(st.session_state.get(f"na_{f}"))
    if f in SLIDERS:
        lo, hi, step, fmt = SLIDERS[f]
        v = st.slider(hc.LABELS[f], min_value=lo, max_value=hi, step=step, format=fmt, key=f, disabled=off,
                      help=HINTS[f])
    else:
        opts = list(hc.CHOICES[f])
        if len(opts) <= 2:
            v = st.radio(hc.LABELS[f], opts, format_func=hc.CHOICES[f].get, key=f, horizontal=True, disabled=off)
        else:
            v = st.selectbox(hc.LABELS[f], opts, format_func=hc.CHOICES[f].get, key=f, disabled=off)
    na = st.checkbox("Not available", key=f"na_{f}")
    return None if na else v


def panel_title(icon, text, sub):
    show(f'<div class="ptitle"><span class="pico">{icon}</span><div><b>{text}</b><i>{sub}</i></div></div>')


def page_patient():
    header("Assess a patient", "Load a real case, or enter your own values and watch the score move.")
    examples = build_examples()

    section("1. Start with a real case",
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

    section("2. Set the values and read the score",
            "Move any slider or tick Not available. The dial responds straight away.")
    left, right = st.columns([1.1, 1], gap="large")

    with right:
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
        if matched and active in REALITY and res["scored"]:
            cls, tag, txt = REALITY[active]
            show(f'<div class="reality {cls}"><div class="rtag">{tag}</div><p>{txt}</p></div>')
        elif matched and active in KIND_META and not res["scored"]:
            show(f'<div class="reality miss"><div class="rtag">{KIND_META[active][0]}</div>'
                 f'<p>{KIND_META[active][4]}</p></div>')
        elif matched and active == "thin":
            show(f'<div class="reality fa"><div class="rtag">THIN DATA</div><p>{KIND_META["thin"][4]}</p></div>')
        if res["scored"] and inputs.get("age") is not None and inputs.get("sex") is not None:
            n_sim = hc.similar_count(inputs["age"], inputs["sex"], stats)
            thin = n_sim < hc.MIN_SIMILAR
            show(f'<div class="cover{" thin" if thin else ""}">Similar patients in the training data '
                 f'(same sex, within 5 years): <b>{n_sim}</b>'
                 f'{". The score is less reliable here." if thin else "."}</div>')
        for w in res.get("warnings", []):
            st.warning(w)

    with left:
        with st.container(border=True):
            panel_title("&#128100;", "Patient", "Who is being assessed")
            a, b = st.columns(2)
            with a: field("age")
            with b: field("sex")
            field("cp")
        with st.container(border=True):
            panel_title("&#129656;", "Vitals and blood work", "From intake and a routine blood test")
            a, b = st.columns(2)
            with a: field("trestbps")
            with b: field("chol")
            field("fbs")
        with st.container(border=True):
            panel_title("&#128200;", "Cardiac tests", "ECG and exercise test")
            field("restecg")
            a, b = st.columns(2)
            with a: field("thalach")
            with b: field("oldpeak")
            field("exang")

    section("3. See why, and how reliable it is")
    c1, c2 = st.columns(2, gap="large")
    with c1:
        show('<div class="h3">Where this patient sits among real test patients</div>')
        h = hist_df(art["test_scores"])
        bars = alt.Chart(h).mark_bar(opacity=.8).encode(
            x=alt.X("lo:Q", title="Model score", scale=alt.Scale(domain=[0, 1])), x2="hi:Q",
            y=alt.Y("n:Q", title="Patients"),
            color=alt.Color("group:N", title=None,
                            scale=alt.Scale(domain=["Had disease", "No disease"], range=[AMBER, BLUE])))
        layers = [bars, alt.Chart(pd.DataFrame({"x": [THR]})).mark_rule(color=INK, strokeDash=[5, 4], size=2).encode(x="x:Q")]
        if res["scored"]:
            layers.append(alt.Chart(pd.DataFrame({"x": [res["score"]]})).mark_rule(color=RED, size=4).encode(x="x:Q"))
        st.altair_chart(polish(alt.layer(*layers).properties(height=260)))
        show('<p class="fine">Dashed line: flag threshold. Red line: this patient. '
             'The two groups overlap, which is why some flags are wrong.</p>')
    with c2:
        show('<div class="h3">What pushed the score</div>')
        contrib = hc.explain(inputs, art) if res["scored"] else None
        if contrib:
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
            show('<div class="cover thin">Complete every field to see what drove the score.</div>')

    show('<div class="h3">How the model did on real patients</div>')
    on_cell = active if (matched and active in REALITY and res["scored"]) else None
    on_col = ("flag" if res["flagged"] else "clear") if res["scored"] else None
    m1, m2 = st.columns([1.1, 1], gap="large")
    with m1:
        show(matrix_html(test_m, on_col, on_cell))
    with m2:
        show('<div class="legendbox">'
             '<div><i style="background:#0F766E"></i><b>Hit</b> a sick patient, flagged</div>'
             '<div><i style="background:#B42318"></i><b>Miss</b> a sick patient, not flagged</div>'
             '<div><i style="background:#B45309"></i><b>False alarm</b> a healthy patient, flagged</div>'
             '<div><i style="background:#2563A8"></i><b>Correct clear</b> a healthy patient, not flagged</div></div>')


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
