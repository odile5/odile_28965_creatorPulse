import os
from typing import Any, Dict, Optional, Tuple

import oracledb
import pandas as pd
import plotly.express as px
import streamlit as st
from dotenv import load_dotenv

load_dotenv()

# ---------------------------------------------------------------------------
# Page Configuration & Design System
# ---------------------------------------------------------------------------
st.set_page_config(
    page_title="CreatorPulse | Social Media Content Performance Tracker",
    page_icon="📊",
    layout="wide",
    initial_sidebar_state="expanded",
)

st.markdown(
    """
    <style>
        .block-container {
            padding-top: 1.75rem;
            padding-bottom: 2.5rem;
        }
        .app-header {
            border-bottom: 1px solid #e2e8f0;
            padding-bottom: 0.9rem;
            margin-bottom: 1.25rem;
        }
        .app-title {
            font-size: 1.65rem;
            font-weight: 700;
            color: #0f172a;
            margin: 0;
            letter-spacing: -0.02em;
        }
        .app-subtitle {
            font-size: 0.9rem;
            color: #475569;
            margin: 0.25rem 0 0 0;
        }
        .section-note {
            font-size: 0.84rem;
            color: #475569;
            background-color: #f8fafc;
            border-left: 3px solid #2563eb;
            padding: 0.6rem 0.85rem;
            border-radius: 0 6px 6px 0;
            margin-bottom: 1rem;
        }
        div[data-testid="stMetric"] {
            background-color: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 0.85rem 1rem;
        }
        div[data-testid="stMetricLabel"] > div {
            font-size: 0.8rem;
            font-weight: 600;
            color: #475569;
        }
        div[data-testid="stMetricValue"] {
            font-size: 1.45rem;
            font-weight: 700;
            color: #0f172a;
        }
    </style>
    """,
    unsafe_allow_html=True,
)


# ---------------------------------------------------------------------------
# Database Connection & Execution Helpers
# ---------------------------------------------------------------------------
def get_db_config() -> Tuple[Optional[str], Optional[str], Optional[str]]:
    user = os.getenv("ORACLE_USER", "").strip()
    password = os.getenv("ORACLE_PASSWORD", "")
    dsn = os.getenv("ORACLE_DSN", "").strip()
    return (
        user if user else None,
        password if password else None,
        dsn if dsn else None,
    )


def open_connection() -> Tuple[Optional[oracledb.Connection], Optional[str]]:
    user, password, dsn = get_db_config()
    missing = []
    if not user:
        missing.append("ORACLE_USER")
    if not password:
        missing.append("ORACLE_PASSWORD")
    if not dsn:
        missing.append("ORACLE_DSN")

    if missing:
        return None, (
            "Missing required environment variable(s): "
            + ", ".join(missing)
            + ". Set them in your environment or a local .env file (see .env.example)."
        )

    try:
        conn = oracledb.connect(user=user, password=password, dsn=dsn)
        return conn, None
    except oracledb.Error as exc:
        err_obj = exc.args[0] if exc.args else exc
        return None, f"Oracle connection failed: {err_obj}"
    except Exception as exc:
        return None, f"Unexpected connection error: {exc}"


# ---------------------------------------------------------------------------
# Verified Base-Table Queries
# ---------------------------------------------------------------------------
LATEST_SNAPSHOT_SQL = """
WITH ranked_metrics AS (
    SELECT
        pm.METRIC_ID,
        pm.POST_ID,
        pm.PLAY_COUNT,
        pm.DIGG_COUNT,
        pm.COMMENT_COUNT,
        pm.SHARE_COUNT,
        pm.REPOST_COUNT,
        pm.COLLECT_COUNT,
        pm.CAPTURED_AT,
        ROW_NUMBER() OVER (
            PARTITION BY pm.POST_ID
            ORDER BY pm.CAPTURED_AT DESC NULLS LAST, pm.METRIC_ID DESC
        ) AS rn
    FROM POST_METRICS pm
)
SELECT
    p.POST_ID,
    p.VIDEO_ID,
    p.POST_URL,
    p.CREATOR_ID,
    c.ANON_CREATOR_HASH,
    p.PLATFORM_ID,
    pl.PLATFORM_CODE,
    pl.PLATFORM_NAME,
    p.LOCATION_ID,
    l.LOCATION_CODE,
    l.REGION_LABEL,
    p.DURATION_SEC,
    p.DESCRIPTION_TEXT,
    p.POSTED_AT,
    rm.METRIC_ID,
    rm.PLAY_COUNT,
    rm.DIGG_COUNT,
    rm.COMMENT_COUNT,
    rm.SHARE_COUNT,
    rm.REPOST_COUNT,
    rm.COLLECT_COUNT,
    rm.CAPTURED_AT
FROM POSTS p
LEFT JOIN CREATORS c
    ON p.CREATOR_ID = c.CREATOR_ID
LEFT JOIN PLATFORMS pl
    ON p.PLATFORM_ID = pl.PLATFORM_ID
LEFT JOIN LOCATIONS l
    ON p.LOCATION_ID = l.LOCATION_ID
LEFT JOIN ranked_metrics rm
    ON p.POST_ID = rm.POST_ID
   AND rm.rn = 1
ORDER BY p.POST_ID DESC
"""

CREATOR_COUNT_SQL = "SELECT COUNT(*) AS TOTAL_CREATORS FROM CREATORS"

POST_SELECTOR_SQL = """
SELECT
    p.POST_ID,
    p.VIDEO_ID,
    pl.PLATFORM_NAME,
    l.REGION_LABEL,
    p.DESCRIPTION_TEXT
FROM POSTS p
LEFT JOIN PLATFORMS pl
    ON p.PLATFORM_ID = pl.PLATFORM_ID
LEFT JOIN LOCATIONS l
    ON p.LOCATION_ID = l.LOCATION_ID
ORDER BY p.POST_ID DESC
"""


def load_dashboard_data() -> Tuple[pd.DataFrame, Optional[int], Optional[str]]:
    """
    Loads latest metric snapshot per post and creator count from verified base tables.
    Preserves NULLs in metric columns so missing values are never silently converted to 0.
    """
    conn, err = open_connection()
    if err or conn is None:
        return pd.DataFrame(), None, err

    try:
        with conn.cursor() as cur:
            cur.execute(LATEST_SNAPSHOT_SQL)
            rows = cur.fetchall()
            cols = [col[0] for col in cur.description]
            df = pd.DataFrame(rows, columns=cols)

            cur.execute(CREATOR_COUNT_SQL)
            creator_row = cur.fetchone()
            total_creators = int(creator_row[0]) if creator_row and creator_row[0] is not None else 0

        if not df.empty:
            numeric_cols = [
                "POST_ID",
                "CREATOR_ID",
                "PLATFORM_ID",
                "LOCATION_ID",
                "DURATION_SEC",
                "METRIC_ID",
                "PLAY_COUNT",
                "DIGG_COUNT",
                "COMMENT_COUNT",
                "SHARE_COUNT",
                "REPOST_COUNT",
                "COLLECT_COUNT",
            ]
            for col in numeric_cols:
                if col in df.columns:
                    df[col] = pd.to_numeric(df[col], errors="coerce")

            required_eng = ["PLAY_COUNT", "DIGG_COUNT", "COMMENT_COUNT", "SHARE_COUNT", "COLLECT_COUNT"]
            has_all_required = df[required_eng].notna().all(axis=1) & (df["PLAY_COUNT"] > 0)

            df["ENGAGEMENT_RATE_PCT"] = pd.NA
            df.loc[has_all_required, "ENGAGEMENT_RATE_PCT"] = (
                (
                    df.loc[has_all_required, "DIGG_COUNT"]
                    + df.loc[has_all_required, "COMMENT_COUNT"]
                    + df.loc[has_all_required, "SHARE_COUNT"]
                    + df.loc[has_all_required, "COLLECT_COUNT"]
                )
                / df.loc[has_all_required, "PLAY_COUNT"]
            ) * 100.0
            df["ENGAGEMENT_RATE_PCT"] = pd.to_numeric(df["ENGAGEMENT_RATE_PCT"], errors="coerce")

        return df, total_creators, None
    except oracledb.Error as exc:
        err_obj = exc.args[0] if exc.args else exc
        return pd.DataFrame(), None, f"Query execution failed: {err_obj}"
    except Exception as exc:
        return pd.DataFrame(), None, f"Unexpected data loading error: {exc}"
    finally:
        try:
            conn.close()
        except Exception:
            pass


def load_post_options() -> Tuple[list, Optional[str]]:
    conn, err = open_connection()
    if err or conn is None:
        return [], err

    try:
        with conn.cursor() as cur:
            cur.execute(POST_SELECTOR_SQL)
            rows = cur.fetchall()

        options = []
        for post_id, video_id, platform_name, region_label, desc_text in rows:
            vid_str = str(video_id) if video_id else "N/A"
            plat_str = str(platform_name) if platform_name else "Unknown Platform"
            reg_str = str(region_label) if region_label else "Unknown Region"
            short_desc = ""
            if desc_text:
                clean_desc = " ".join(str(desc_text).split())
                short_desc = f" — {clean_desc[:45]}..." if len(clean_desc) > 45 else f" — {clean_desc}"
            label = f"POST_ID {post_id} | Video: {vid_str} | {plat_str} ({reg_str}){short_desc}"
            options.append({"post_id": int(post_id), "label": label})
        return options, None
    except oracledb.Error as exc:
        err_obj = exc.args[0] if exc.args else exc
        return [], f"Failed to load posts: {err_obj}"
    finally:
        try:
            conn.close()
        except Exception:
            pass


# ---------------------------------------------------------------------------
# Existing PL/SQL Procedure Caller: PRC_LOG_METRICS
# ---------------------------------------------------------------------------
def call_prc_log_metrics(
    post_id: int,
    play_count: int,
    digg_count: int,
    comment_count: int,
    share_count: int,
    repost_count: int,
    collect_count: int,
) -> Dict[str, Any]:
    """
    Calls existing procedure PRC_LOG_METRICS with exact parameter order:
      1. p_post_id (IN)
      2. p_play_count (IN)
      3. p_digg_count (IN)
      4. p_comment_count (IN)
      5. p_share_count (IN)
      6. p_repost_count (IN)
      7. p_collect_count (IN)
      8. p_metric_id (OUT NUMBER)
      9. p_status_msg (OUT VARCHAR2)

    Commits only when status indicates success and a metric ID is returned;
    rolls back on failure or exception.
    """
    conn, err = open_connection()
    if err or conn is None:
        return {
            "success": False,
            "metric_id": None,
            "status_msg": err or "Database connection unavailable.",
            "committed": False,
        }

    try:
        with conn.cursor() as cur:
            out_metric_id = cur.var(oracledb.NUMBER)
            out_status_msg = cur.var(oracledb.STRING, 4000)

            cur.callproc(
                "PRC_LOG_METRICS",
                [
                    post_id,
                    play_count,
                    digg_count,
                    comment_count,
                    share_count,
                    repost_count,
                    collect_count,
                    out_metric_id,
                    out_status_msg,
                ],
            )

            metric_id_val = out_metric_id.getvalue()
            status_msg_val = out_status_msg.getvalue() or ""
            status_upper = str(status_msg_val).strip().upper()

            has_error_word = any(
                token in status_upper
                for token in ["ERROR", "FAIL", "INVALID", "NOT FOUND", "ORA-"]
            )
            has_success_word = any(
                token in status_upper
                for token in ["SUCCESS", "LOGGED", "INSERTED", "OK"]
            )
            is_success = (not has_error_word) and (has_success_word or metric_id_val is not None)

            if is_success:
                conn.commit()
                return {
                    "success": True,
                    "metric_id": int(metric_id_val) if metric_id_val is not None else None,
                    "status_msg": str(status_msg_val),
                    "committed": True,
                }
            else:
                conn.rollback()
                return {
                    "success": False,
                    "metric_id": int(metric_id_val) if metric_id_val is not None else None,
                    "status_msg": str(status_msg_val) or "Procedure returned a non-success status.",
                    "committed": False,
                }

    except oracledb.Error as exc:
        try:
            conn.rollback()
        except Exception:
            pass
        err_obj = exc.args[0] if exc.args else exc
        return {
            "success": False,
            "metric_id": None,
            "status_msg": f"Oracle error during PRC_LOG_METRICS: {err_obj}",
            "committed": False,
        }
    except Exception as exc:
        try:
            conn.rollback()
        except Exception:
            pass
        return {
            "success": False,
            "metric_id": None,
            "status_msg": f"Unexpected error during PRC_LOG_METRICS: {exc}",
            "committed": False,
        }
    finally:
        try:
            conn.close()
        except Exception:
            pass


# ---------------------------------------------------------------------------
# Formatting Helpers (Preserving Missing Values)
# ---------------------------------------------------------------------------
def fmt_int_or_missing(val: Any) -> str:
    if pd.isna(val):
        return "Missing"
    return f"{int(round(float(val))):,}"


def fmt_pct_or_missing(val: Any) -> str:
    if pd.isna(val):
        return "N/A"
    return f"{float(val):.2f}%"


# ---------------------------------------------------------------------------
# Header & Navigation
# ---------------------------------------------------------------------------
st.markdown(
    """
    <div class="app-header">
        <p class="app-title">CreatorPulse</p>
        <p class="app-subtitle">Social Media Content Performance Tracker — INSY 8311 PL/SQL Innovation Component</p>
    </div>
    """,
    unsafe_allow_html=True,
)

page = st.sidebar.radio(
    "Navigation",
    [
        "Overview & Performance",
        "Visual Analytics",
        "Record New Metrics",
    ],
)

st.sidebar.markdown("---")
if st.sidebar.button("Refresh Data from Oracle", use_container_width=True):
    st.rerun()

_, _, dsn_preview = get_db_config()
st.sidebar.caption(f"Target DSN: `{dsn_preview or 'Not set in environment'}`")
st.sidebar.caption("Snapshots: Latest per POST_ID (`CAPTURED_AT DESC, METRIC_ID DESC`)")

df, total_creators, db_error = load_dashboard_data()

if db_error:
    st.error(db_error)
    st.info(
        "Verify that `ORACLE_USER`, `ORACLE_PASSWORD`, and `ORACLE_DSN` are configured in your "
        "environment or `.env` file, and that your Oracle listener and service `WED_28965_ODILE_CP_DB` are running."
    )
    if page != "Record New Metrics":
        st.stop()


# ---------------------------------------------------------------------------
# Page 1: Dashboard Overview & Post Performance Table
# ---------------------------------------------------------------------------
if page == "Overview & Performance":
    st.markdown(
        """
        <div class="section-note">
            <strong>Data Integrity Rule:</strong> Totals and comparisons use only the <strong>latest metric snapshot per post</strong>.
            Missing database values (<code>NULL</code>) are preserved as missing rather than converted to zero.
            <strong>CreatorPulse Dashboard Engagement Rate (%)</strong> =
            <code>((Likes + Comments + Shares + Saves) / Views) * 100</code>, computed only when
            <code>Views &gt; 0</code> and Likes, Comments, Shares, and Saves are all non-null.
        </div>
        """,
        unsafe_allow_html=True,
    )

    total_posts = int(df["POST_ID"].nunique()) if not df.empty else 0
    total_views = df["PLAY_COUNT"].sum(skipna=True) if not df.empty else 0
    total_likes = df["DIGG_COUNT"].sum(skipna=True) if not df.empty else 0
    total_comments = df["COMMENT_COUNT"].sum(skipna=True) if not df.empty else 0
    total_shares = df["SHARE_COUNT"].sum(skipna=True) if not df.empty else 0
    total_saves = df["COLLECT_COUNT"].sum(skipna=True) if not df.empty else 0

    k1, k2, k3, k4 = st.columns(4)
    k1.metric("Total Posts", f"{total_posts:,}")
    k2.metric("Total Creators", f"{total_creators:,}" if total_creators is not None else "N/A")
    k3.metric("Total Views", f"{int(total_views):,}")
    k4.metric("Total Likes", f"{int(total_likes):,}")

    k5, k6, k7, _ = st.columns(4)
    k5.metric("Total Comments", f"{int(total_comments):,}")
    k6.metric("Total Shares", f"{int(total_shares):,}")
    k7.metric("Total Saves", f"{int(total_saves):,}")

    st.markdown("---")
    st.subheader("Post Performance")

    if df.empty:
        st.warning("No post records found in POSTS.")
    else:
        f_col1, f_col2, f_col3 = st.columns(3)

        platform_vals = sorted([x for x in df["PLATFORM_NAME"].dropna().unique()])
        location_vals = sorted([x for x in df["REGION_LABEL"].dropna().unique()])

        selected_platforms = f_col1.multiselect("Filter by Platform", platform_vals, default=platform_vals)
        selected_locations = f_col2.multiselect("Filter by Location", location_vals, default=location_vals)
        search_video = f_col3.text_input("Search Video ID or Post ID", placeholder="e.g., 731... or 101")

        sort_options = {
            "Post ID (Newest/High to Low)": ("POST_ID", False),
            "Views (High to Low)": ("PLAY_COUNT", False),
            "Likes (High to Low)": ("DIGG_COUNT", False),
            "Comments (High to Low)": ("COMMENT_COUNT", False),
            "Shares (High to Low)": ("SHARE_COUNT", False),
            "Saves (High to Low)": ("COLLECT_COUNT", False),
            "Engagement Rate % (High to Low)": ("ENGAGEMENT_RATE_PCT", False),
            "Engagement Rate % (Low to High)": ("ENGAGEMENT_RATE_PCT", True),
        }
        sort_choice = st.selectbox("Sort Posts By", list(sort_options.keys()), index=1)

        filtered = df.copy()
        if selected_platforms:
            filtered = filtered[filtered["PLATFORM_NAME"].isin(selected_platforms)]
        else:
            filtered = filtered.iloc[0:0]

        if selected_locations:
            filtered = filtered[filtered["REGION_LABEL"].isin(selected_locations)]
        else:
            filtered = filtered.iloc[0:0]

        if search_video.strip():
            term = search_video.strip().lower()
            post_id_match = filtered["POST_ID"].astype(str).str.lower().str.contains(term, na=False)
            video_id_match = filtered["VIDEO_ID"].astype(str).str.lower().str.contains(term, na=False)
            filtered = filtered[post_id_match | video_id_match]

        sort_col, sort_asc = sort_options[sort_choice]
        if sort_col in filtered.columns:
            filtered = filtered.sort_values(by=sort_col, ascending=sort_asc, na_position="last")

        display_df = pd.DataFrame(
            {
                "Post ID": filtered["POST_ID"].apply(lambda x: int(x) if pd.notna(x) else None),
                "Video ID": filtered["VIDEO_ID"].fillna("Missing"),
                "Platform": filtered["PLATFORM_NAME"].fillna("Unknown"),
                "Location": filtered["REGION_LABEL"].fillna("Unknown"),
                "Views": filtered["PLAY_COUNT"].apply(fmt_int_or_missing),
                "Likes": filtered["DIGG_COUNT"].apply(fmt_int_or_missing),
                "Comments": filtered["COMMENT_COUNT"].apply(fmt_int_or_missing),
                "Shares": filtered["SHARE_COUNT"].apply(fmt_int_or_missing),
                "Saves": filtered["COLLECT_COUNT"].apply(fmt_int_or_missing),
                "Engagement Rate (%)": filtered["ENGAGEMENT_RATE_PCT"].apply(fmt_pct_or_missing),
                "Captured At": filtered["CAPTURED_AT"].astype(str).replace("NaT", "No Snapshot"),
            }
        )

        st.caption(
            f"Showing {len(display_df):,} of {len(df):,} posts. "
            "Note: Engagement Rate (%) is a CreatorPulse dashboard calculation and is not claimed to match FN_ENGAGEMENT_RATE."
        )
        st.dataframe(display_df, use_container_width=True, hide_index=True)


# ---------------------------------------------------------------------------
# Page 2: Visual Analytics
# ---------------------------------------------------------------------------
elif page == "Visual Analytics":
    st.subheader("Visual Analytics (Latest Snapshot per Post)")
    st.caption(
        "All charts use live records from POSTS, PLATFORMS, LOCATIONS, and the latest snapshot per post in POST_METRICS. "
        "Missing values are excluded rather than converted to zero."
    )

    if df.empty:
        st.warning("No data available to plot.")
    else:
        c1, c2 = st.columns(2)

        with c1:
            st.markdown("#### Views by Platform")
            plat_views = (
                df.groupby("PLATFORM_NAME", dropna=False)["PLAY_COUNT"]
                .sum(min_count=1)
                .reset_index()
                .dropna(subset=["PLAY_COUNT"])
                .sort_values("PLAY_COUNT", ascending=False)
            )
            plat_views["PLATFORM_NAME"] = plat_views["PLATFORM_NAME"].fillna("Unknown")
            if plat_views.empty:
                st.info("No non-null view counts available by platform.")
            else:
                fig_vp = px.bar(
                    plat_views,
                    x="PLATFORM_NAME",
                    y="PLAY_COUNT",
                    labels={"PLATFORM_NAME": "Platform", "PLAY_COUNT": "Total Views"},
                )
                st.plotly_chart(fig_vp, use_container_width=True)

        with c2:
            st.markdown("#### Engagement Rate (%) by Platform")
            eng_valid = df.dropna(subset=["ENGAGEMENT_RATE_PCT"]).copy()
            if eng_valid.empty:
                st.info("No posts have complete non-null engagement inputs with Views > 0.")
            else:
                plat_eng = (
                    eng_valid.groupby("PLATFORM_NAME", dropna=False)["ENGAGEMENT_RATE_PCT"]
                    .mean()
                    .reset_index()
                    .sort_values("ENGAGEMENT_RATE_PCT", ascending=False)
                )
                plat_eng["PLATFORM_NAME"] = plat_eng["PLATFORM_NAME"].fillna("Unknown")
                fig_ep = px.bar(
                    plat_eng,
                    x="PLATFORM_NAME",
                    y="ENGAGEMENT_RATE_PCT",
                    labels={
                        "PLATFORM_NAME": "Platform",
                        "ENGAGEMENT_RATE_PCT": "Mean Engagement Rate (%)",
                    },
                )
                st.plotly_chart(fig_ep, use_container_width=True)

        c3, c4 = st.columns(2)

        with c3:
            st.markdown("#### Views by Location")
            loc_perf = (
                df.groupby("REGION_LABEL", dropna=False)["PLAY_COUNT"]
                .sum(min_count=1)
                .reset_index()
                .dropna(subset=["PLAY_COUNT"])
                .sort_values("PLAY_COUNT", ascending=False)
            )
            loc_perf["REGION_LABEL"] = loc_perf["REGION_LABEL"].fillna("Unknown")
            if loc_perf.empty:
                st.info("No non-null view counts available by location.")
            else:
                fig_loc = px.bar(
                    loc_perf,
                    x="REGION_LABEL",
                    y="PLAY_COUNT",
                    labels={"REGION_LABEL": "Location Region", "PLAY_COUNT": "Total Views"},
                )
                st.plotly_chart(fig_loc, use_container_width=True)

        with c4:
            st.markdown("#### Top-Performing Posts (by Views)")
            top_posts = (
                df.dropna(subset=["PLAY_COUNT"])
                .sort_values("PLAY_COUNT", ascending=False)
                .head(10)
                .copy()
            )
            if top_posts.empty:
                st.info("No posts with non-null view counts available.")
            else:
                top_posts["POST_LABEL"] = top_posts.apply(
                    lambda r: f"Post {int(r['POST_ID'])} ({r['VIDEO_ID']})"
                    if pd.notna(r["VIDEO_ID"])
                    else f"Post {int(r['POST_ID'])}",
                    axis=1,
                )
                fig_top = px.bar(
                    top_posts,
                    x="PLAY_COUNT",
                    y="POST_LABEL",
                    orientation="h",
                    labels={"PLAY_COUNT": "Views", "POST_LABEL": "Post"},
                )
                fig_top.update_layout(yaxis={"categoryorder": "total ascending"})
                st.plotly_chart(fig_top, use_container_width=True)

        st.markdown("#### Likes, Comments, Shares, and Saves by Platform")
        eng_breakdown = (
            df.groupby("PLATFORM_NAME", dropna=False)[
                ["DIGG_COUNT", "COMMENT_COUNT", "SHARE_COUNT", "COLLECT_COUNT"]
            ]
            .sum(min_count=1)
            .reset_index()
        )
        eng_breakdown["PLATFORM_NAME"] = eng_breakdown["PLATFORM_NAME"].fillna("Unknown")
        melted = eng_breakdown.melt(
            id_vars=["PLATFORM_NAME"],
            value_vars=["DIGG_COUNT", "COMMENT_COUNT", "SHARE_COUNT", "COLLECT_COUNT"],
            var_name="Metric",
            value_name="Count",
        ).dropna(subset=["Count"])

        metric_labels = {
            "DIGG_COUNT": "Likes (DIGG_COUNT)",
            "COMMENT_COUNT": "Comments (COMMENT_COUNT)",
            "SHARE_COUNT": "Shares (SHARE_COUNT)",
            "COLLECT_COUNT": "Saves (COLLECT_COUNT)",
        }
        melted["Metric Label"] = melted["Metric"].map(metric_labels)

        if melted.empty:
            st.info("No non-null engagement counts available for comparison.")
        else:
            fig_comp = px.bar(
                melted,
                x="PLATFORM_NAME",
                y="Count",
                color="Metric Label",
                barmode="group",
                labels={"PLATFORM_NAME": "Platform", "Count": "Total Count"},
            )
            st.plotly_chart(fig_comp, use_container_width=True)


# ---------------------------------------------------------------------------
# Page 3: Record New Metrics (Calls Existing PRC_LOG_METRICS Procedure)
# ---------------------------------------------------------------------------
elif page == "Record New Metrics":
    st.subheader("Record New Post Metrics")
    st.markdown(
        """
        <div class="section-note">
            Submissions call your existing PL/SQL procedure <code>PRC_LOG_METRICS</code> directly (no direct <code>INSERT</code>).
            The application commits only when Oracle indicates success and rolls back on failure.
        </div>
        """,
        unsafe_allow_html=True,
    )

    post_options, post_err = load_post_options()
    if post_err:
        st.error(post_err)
        st.stop()

    if not post_options:
        st.warning("No posts found in POSTS. Add a post in Oracle before logging metrics.")
        st.stop()

    label_to_id = {item["label"]: item["post_id"] for item in post_options}
    labels = [item["label"] for item in post_options]

    with st.form("log_metrics_form", clear_on_submit=False):
        selected_label = st.selectbox("1. Select Existing Post", labels)

        col_a, col_b, col_c = st.columns(3)
        views_val = col_a.number_input("2. Views (PLAY_COUNT)", min_value=-1_000_000_000_000, value=0, step=1)
        likes_val = col_b.number_input("3. Likes (DIGG_COUNT)", min_value=-1_000_000_000_000, value=0, step=1)
        comments_val = col_c.number_input("4. Comments (COMMENT_COUNT)", min_value=-1_000_000_000_000, value=0, step=1)

        col_d, col_e, col_f = st.columns(3)
        shares_val = col_d.number_input("5. Shares (SHARE_COUNT)", min_value=-1_000_000_000_000, value=0, step=1)
        reposts_val = col_e.number_input("6. Reposts (REPOST_COUNT)", min_value=-1_000_000_000_000, value=0, step=1)
        saves_val = col_f.number_input("7. Saves (COLLECT_COUNT)", min_value=-1_000_000_000_000, value=0, step=1)

        submitted = st.form_submit_button("8. Submit Metrics via PRC_LOG_METRICS", type="primary")

    if submitted:
        post_id = label_to_id[selected_label]
        metric_inputs = {
            "Views (PLAY_COUNT)": int(views_val),
            "Likes (DIGG_COUNT)": int(likes_val),
            "Comments (COMMENT_COUNT)": int(comments_val),
            "Shares (SHARE_COUNT)": int(shares_val),
            "Reposts (REPOST_COUNT)": int(reposts_val),
            "Saves (COLLECT_COUNT)": int(saves_val),
        }

        negative_fields = [name for name, val in metric_inputs.items() if val < 0]
        if negative_fields:
            st.error(
                "Validation failed: metric values cannot be negative for: "
                + ", ".join(negative_fields)
                + ". Procedure PRC_LOG_METRICS was not called."
            )
        else:
            result = call_prc_log_metrics(
                post_id=post_id,
                play_count=int(views_val),
                digg_count=int(likes_val),
                comment_count=int(comments_val),
                share_count=int(shares_val),
                repost_count=int(reposts_val),
                collect_count=int(saves_val),
            )

            st.write("**Oracle Status Message:**", result["status_msg"])
            if result["metric_id"] is not None:
                st.write("**Returned METRIC_ID:**", result["metric_id"])

            if result["success"]:
                st.success("Metrics logged and committed to Oracle. Refreshing dashboard data...")
                st.rerun()
            else:
                st.error("Procedure reported failure or an error occurred; transaction was rolled back.")
