import pandas as pd
import plotly.graph_objects as go
import streamlit as st

from analytics_core import load, select

st.set_page_config(page_title="Olist | Brazil", layout="wide")
st.html("""<style>
.stMainBlockContainer{padding-top:3.5rem}
[data-testid=stMetric]{background:white;border-radius:14px;padding:16px;border-top:3px solid #087F79}
[data-testid=stMetricValue]{font-size:clamp(18px,1.65vw,31px);font-weight:650}
h1{letter-spacing:-1.6px}
</style>""")
pages = ["Executive Overview", "Sales Analytics", "Customer Analytics",
         "Product Analytics", "Delivery & Logistics Analytics"]
data = st.cache_data(load)()
with st.sidebar:
    st.markdown("## Olist  /  Brazil")
    st.caption("MARKETPLACE ANALYTICS")
    page = st.radio("Workspace", pages, label_visibility="collapsed")
    st.divider()
    if st.button("Reset filters", width="stretch"):
        for key in ("year", "state", "category"):
            st.session_state[key] = None
    year = st.selectbox("Purchase year", ["2016", "2017", "2018"], index=None,
                        placeholder="All years", key="year")
    state = st.selectbox("Destination state", sorted(data[0].state.unique()),
                         index=None, placeholder="All states", key="state")
    category = st.selectbox("Product category", sorted(data[1].category.unique()),
                            index=None, placeholder="All categories", key="category")
    st.caption("Chippa Pavan Kumar  ·  [GitHub](https://github.com/pavankumarchippa74/ecommerce-analytics)")
    st.caption("[Olist data](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) · Adapted under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)")
st.caption("BRAZIL    /    " + (year or "2016 – 2018") + "    /    " + (state or "All states") + "    /    " + (category or "All categories"))
st.title(page)
o, d, s, p = select(data, year, state, category)
if category:
    st.caption("Revenue covers selected items. Orders, customers, delivery and payments cover whole orders containing them.")
if o.empty:
    st.info("No matching orders. Broaden your filters.")
    st.stop()
money = lambda n: f"R$ {n:,.2f}"
rate = lambda n, base: f"{n/base:.2%}" if base else "—"
sales = s.price.sum() / 100
buyers = d.buyer.value_counts()
repeat = (buyers > 1).sum()
known = d[d.timing.isin(["On Time", "Late"])]
days = d.loc[d.days >= 0, "days"]
cancel = (o.status == "canceled").sum()
monthly = s.groupby("month").price.sum() / 100
categories = s.groupby("category").price.sum() / 100
states = s.groupby("state").price.sum() / 100
methods = p.groupby("method").paid.sum() / 100
revenue = ("Revenue", money(sales), "Delivered merchandise excluding freight")
orders = ("Orders", f"{len(o):,}", "All matching orders including cancellations")
customers = ("Buyers", f"{len(buyers):,}", "Distinct buyers of delivered orders")
units = ("Units sold", f"{len(s):,}", "One unit per delivered item row")
basket = ("Average basket", money(sales/len(d)) if len(d) else "—", "Revenue per delivered order")
success = ("Delivered", rate(len(d), len(o)), f"{len(d):,} of {len(o):,} orders")
navy, teal, orange = "#133853", "#087F79", "#DF742E"


def cards(*metrics):
    for column, (label, value, detail) in zip(st.columns(len(metrics)), metrics):
        column.metric(label, value, help=detail)


def plot(title, series, trend=False, color=teal):
    with st.container(border=True):
        st.markdown(f"**{title}**")
        if series.dropna().empty:
            st.caption("No observations for this selection.")
            return
        if trend:
            trace = go.Scatter(x=series.index, y=series.values, mode="lines+markers",
                               line=dict(color=color, width=3), fill="tozeroy",
                               fillcolor="rgba(8,127,121,.09)")
        else:
            top = series.nlargest(10).sort_values()
            trace = go.Bar(x=top.values, y=top.index.astype(str), orientation="h",
                           marker_color=color, width=.62)
        fig = go.Figure(trace)
        fig.update_layout(height=300, margin=dict(l=8,r=15,t=12,b=10),
                          paper_bgcolor="white", plot_bgcolor="white",
                          font=dict(color=navy), separators=".,")
        fig.update_yaxes(automargin=True, gridcolor="#E9EFF2", type="linear" if trend else "category")
        fig.update_xaxes(automargin=True, gridcolor="#E9EFF2")
        st.plotly_chart(fig, theme=None, config={"displayModeBar":False}, key=title)


def pair(left, right):
    for col, args in zip(st.columns([1.3, 1]), (left, right)):
        with col:
            plot(*args)


if d.empty:
    st.warning("No delivered orders in this selection.")
if page == pages[0]:
    cards(revenue, orders, customers, success)
    pair(("Monthly sales · BRL", monthly, True), ("Top destinations · BRL", states, False, navy))
    if sales:
        st.info(f"{states.idxmax()} accounts for {states.max()/sales:.1%} of sales. "
                f"{categories.idxmax()} leads categories with {money(categories.max())}.")
elif page == pages[1]:
    cards(revenue, basket, units, ("Payments", money(methods.sum()), "Delivered payment records including freight"))
    pair(("Monthly sales · BRL", monthly, True), ("Payment method · BRL", methods, False, navy))
    history = select(data, None, state, category)[2].groupby("month").price.sum()
    history.index = pd.PeriodIndex(history.index, freq="M")
    history = history.asfreq("M") if history.empty else history.reindex(pd.period_range(history.index.min(), history.index.max(), freq="M"))
    for lag, name in [(1, "Monthly"), (12, "Year-over-year")]:
        growth = history.pct_change(lag, fill_method=None).mul(100)
        growth.index = growth.index.astype(str)
        plot(name + " revenue growth · %", growth.reindex(monthly.index), True, navy)
    st.caption("Prior periods can precede the year filter. Missing comparison periods are excluded. August 2018 is partial.")
elif page == pages[2]:
    cards(customers, ("One purchase", f"{len(buyers)-repeat:,}", "Exactly one delivered order"),
          ("Repeat buyers", f"{repeat:,}", "Two or more delivered orders"),
          ("Repeat rate", rate(repeat,len(buyers)), "Within this selection"))
    pair(("Distinct buyers by month", d.groupby("month").buyer.nunique(), True),
          ("Buyers by order frequency", buyers.value_counts(), False, navy))
    if len(buyers):
        st.info(f"Average spend per buyer is {money(sales/len(buyers))}. Recent buyers have less time to return.")
elif page == pages[3]:
    cards(revenue, units, ("Categories", len(categories), "Includes unknown labels"),
          ("Average unit price", money(sales/len(s)) if len(s) else "—", "Revenue per unit"))
    pair(("Top categories · BRL", categories), ("Top categories · units", s.category.value_counts(), False, navy))
    plot("Monthly product sales · BRL", monthly, True)
else:
    cards(success, ("On time", rate((known.timing=="On Time").sum(),len(known)), "Known delivery outcomes only"),
          ("Mean days", f"{days.mean():.2f}" if len(days) else "—", "Elapsed days from purchase"),
          ("Cancelled", rate(cancel,len(o)), f"{cancel:,} cancellations"))
    pair(("Mean delivery days by month", d[d.days>=0].groupby("month").days.mean(), True),
          ("Delivery outcomes", d.timing.value_counts(), False, navy))
    plot("Late orders by destination", d[d.timing=="Late"].state.value_counts(), False, orange)
    st.info(f"{len(d)-len(known):,} unknown outcomes excluded from the on-time rate. {cancel:,} orders were cancelled.")
st.caption("Purchase dates span September 2016 to October 2018. Delivered purchases end August 29, 2018. Boundary years are partial.")
