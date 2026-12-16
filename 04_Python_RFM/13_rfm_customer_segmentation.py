
# ============================================================
# OLIST E-COMMERCE CAPSTONE
# RFM Customer Segmentation
# ============================================================

import pandas as pd
from pathlib import Path


# ============================================================
# 1. DATA LOADING
# ============================================================

BASE_DIR = Path(__file__).resolve().parent
PROJECT_DIR = BASE_DIR.parent

INPUT_FILE = PROJECT_DIR / "03_Cleaned_Data" / "olist_order_analysis.csv"

required_columns = [
    "customer_unique_id",
    "order_id",
    "order_purchase_timestamp",
    "order_status",
    "total_order_value"
]

df = pd.read_csv(
    INPUT_FILE,
    usecols=required_columns,
    parse_dates=["order_purchase_timestamp"]
)

print("\n--- SOURCE DATA VALIDATION ---")

print("Total orders:", len(df))
print("Unique orders:", df["order_id"].nunique())
print("Duplicate orders:", df["order_id"].duplicated().sum())
print("Unique customers:", df["customer_unique_id"].nunique())


# ============================================================
# 2. FILTER DELIVERED PURCHASES
# ============================================================

delivered = df.loc[
    df["order_status"] == "delivered"
].copy()

print("\n--- DELIVERED PURCHASE VALIDATION ---")

print("Delivered orders:", len(delivered))
print("\nMissing values:")
print(delivered[required_columns].isna().sum())

# Critical validation checks

assert df["order_id"].notna().all(), \
    "Missing order identifiers detected"

assert df["order_id"].is_unique, \
    "Duplicate orders detected"

assert not delivered[required_columns].isna().any().any(), \
    "Missing values detected in delivered purchases"

assert delivered["total_order_value"].gt(0).all(), \
    "Non-positive order values detected"


# ============================================================
# 3. DEFINE HISTORICAL REFERENCE DATE
# ============================================================

reference_date = (
    delivered["order_purchase_timestamp"].max().normalize()
    + pd.Timedelta(days=1)
)

print("\n--- REFERENCE DATE ---")

print(
    "Earliest purchase:",
    delivered["order_purchase_timestamp"].min().date()
)

print(
    "Latest purchase:",
    delivered["order_purchase_timestamp"].max().date()
)

print("Reference date:", reference_date.date())


# ============================================================
# 4. CALCULATE CUSTOMER-LEVEL RFM METRICS
# ============================================================

rfm = delivered.groupby(
    "customer_unique_id",
    as_index=False
).agg(
    last_purchase_date=("order_purchase_timestamp", "max"),
    frequency=("order_id", "nunique"),
    monetary=("total_order_value", "sum")
)

rfm["recency"] = (
    reference_date
    - rfm["last_purchase_date"].dt.normalize()
).dt.days

rfm["monetary"] = rfm["monetary"].round(2)

rfm = rfm[
    [
        "customer_unique_id",
        "last_purchase_date",
        "recency",
        "frequency",
        "monetary"
    ]
]


# ============================================================
# 5. RECONCILE RFM METRICS WITH SQL RESULTS
# ============================================================

total_customers = len(rfm)

single_purchase_customers = (
    rfm["frequency"] == 1
).sum()

repeat_customers = (
    rfm["frequency"] > 1
).sum()

repeat_rate = repeat_customers / total_customers * 100

print("\n--- RFM KPI VALIDATION ---")

print("Purchasing customers:", total_customers)
print("Single-purchase customers:", single_purchase_customers)
print("Repeat customers:", repeat_customers)
print(f"Repeat purchase rate: {repeat_rate:.2f}%")
print("Total delivered orders:", rfm["frequency"].sum())
print(f"Total monetary value: R${rfm['monetary'].sum():,.2f}")

# Reconciliation checks

assert rfm["customer_unique_id"].is_unique, \
    "Duplicate customers detected"

assert rfm["frequency"].sum() == len(delivered), \
    "Order count reconciliation failed"

assert abs(
    rfm["monetary"].sum()
    - delivered["total_order_value"].sum()
) < 0.01, "Monetary reconciliation failed"

assert rfm["recency"].ge(1).all(), \
    "Invalid recency values detected"

print("\nAll RFM reconciliation checks passed.")


# ============================================================
# 6. EXPLORE RFM DISTRIBUTIONS
# ============================================================

print("\n--- RFM DATA PREVIEW ---")

print(rfm.head().to_string(index=False))

print("\n--- RFM DESCRIPTIVE STATISTICS ---")

print(
    rfm[["recency", "frequency", "monetary"]]
    .describe()
    .round(2)
)

print("\n--- FREQUENCY DISTRIBUTION ---")

frequency_distribution = (
    rfm["frequency"]
    .value_counts()
    .sort_index()
    .rename_axis("purchase_count")
    .reset_index(name="customers")
)

frequency_distribution["customer_pct"] = (
    frequency_distribution["customers"]
    / total_customers * 100
).round(4)

print(frequency_distribution.to_string(index=False))

print("\n--- RECENCY AND MONETARY PERCENTILES ---")

print(
    rfm[["recency", "monetary"]]
    .quantile([0.2, 0.4, 0.6, 0.8])
    .round(2)
)

print("\nRFM calculation completed successfully.")


# ============================================================
# 7. RFM SCORING
# ============================================================

# Calculate percentile thresholds dynamically

r_quantiles = rfm["recency"].quantile(
    [0.2, 0.4, 0.6, 0.8]
)

m_quantiles = rfm["monetary"].quantile(
    [0.2, 0.4, 0.6, 0.8]
)


# Recency scoring: lower recency = higher score

def calculate_r_score(value):

    if value <= r_quantiles.loc[0.2]:
        return 5
    elif value <= r_quantiles.loc[0.4]:
        return 4
    elif value <= r_quantiles.loc[0.6]:
        return 3
    elif value <= r_quantiles.loc[0.8]:
        return 2
    else:
        return 1


# Monetary scoring: higher spending = higher score

def calculate_m_score(value):

    if value <= m_quantiles.loc[0.2]:
        return 1
    elif value <= m_quantiles.loc[0.4]:
        return 2
    elif value <= m_quantiles.loc[0.6]:
        return 3
    elif value <= m_quantiles.loc[0.8]:
        return 4
    else:
        return 5


# Apply RFM scoring

rfm["r_score"] = rfm["recency"].apply(
    calculate_r_score
)

rfm["f_score"] = rfm["frequency"].clip(
    upper=5
)

rfm["m_score"] = rfm["monetary"].apply(
    calculate_m_score
)


# Create combined RFM code

rfm["rfm_code"] = (
    rfm["r_score"].astype(str)
    + rfm["f_score"].astype(str)
    + rfm["m_score"].astype(str)
)


# Create total RFM score

rfm["rfm_score"] = (
    rfm["r_score"]
    + rfm["f_score"]
    + rfm["m_score"]
)


print("\n--- RFM SCORING PREVIEW ---")

print(rfm.head().to_string(index=False))


# Examine score distributions

print("\n--- RFM SCORE DISTRIBUTIONS ---")

score_distribution = pd.DataFrame({
    "recency_customers":
        rfm["r_score"].value_counts(),

    "frequency_customers":
        rfm["f_score"].value_counts(),

    "monetary_customers":
        rfm["m_score"].value_counts()
}).sort_index()

print(score_distribution)


# ============================================================
# 8. CUSTOMER SEGMENTATION
# ============================================================

def assign_segment(row):

    r = row["r_score"]
    f = row["f_score"]
    m = row["m_score"]

    # Repeat customer segments

    if f >= 2:

        if r >= 4 and m >= 4:
            return "Champions"

        elif r >= 3:
            return "Active Repeat Customers"

        else:
            return "At-Risk Repeat Customers"

    # One-time customer segments

    else:

        if m >= 4:
            return "High-Value One-Time Customers"

        elif r >= 4:
            return "Recent One-Time Customers"

        elif r == 3:
            return "Other One-Time Customers"

        else:
            return "Inactive One-Time Customers"


rfm["customer_segment"] = rfm.apply(
    assign_segment,
    axis=1
)


# Create customer purchase type

rfm["customer_type"] = rfm["frequency"].apply(
    lambda x: "Repeat Customer"
    if x > 1
    else "One-Time Customer"
)


# Retain reference date for reproducibility

rfm["reference_date"] = reference_date.date()


print("\n--- CUSTOMER SEGMENT DISTRIBUTION ---")

print(rfm["customer_segment"].value_counts())


# ============================================================
# 9. SEGMENT PERFORMANCE ANALYSIS
# ============================================================

segment_summary = rfm.groupby(
    "customer_segment",
    as_index=False
).agg(
    customer_count=("customer_unique_id", "nunique"),
    total_orders=("frequency", "sum"),
    total_monetary=("monetary", "sum"),
    avg_recency=("recency", "mean"),
    avg_frequency=("frequency", "mean"),
    avg_monetary=("monetary", "mean"),
    avg_rfm_score=("rfm_score", "mean")
)


# Customer contribution percentage

segment_summary["customer_pct"] = (
    segment_summary["customer_count"]
    / len(rfm) * 100
)


# Monetary contribution percentage

segment_summary["monetary_pct"] = (
    segment_summary["total_monetary"]
    / rfm["monetary"].sum() * 100
)


# Average order value within each segment

segment_summary["avg_order_value"] = (
    segment_summary["total_monetary"]
    / segment_summary["total_orders"]
)


# Sort by monetary contribution

segment_summary = segment_summary.sort_values(
    "total_monetary",
    ascending=False
).reset_index(drop=True)


# Arrange output columns

segment_summary = segment_summary[
    [
        "customer_segment",
        "customer_count",
        "customer_pct",
        "total_orders",
        "total_monetary",
        "monetary_pct",
        "avg_recency",
        "avg_frequency",
        "avg_monetary",
        "avg_order_value",
        "avg_rfm_score"
    ]
]


print("\n--- RFM SEGMENT PERFORMANCE SUMMARY ---")

print(
    segment_summary.round(2).to_string(index=False)
)


# ============================================================
# 10. FINAL SEGMENTATION VALIDATION
# ============================================================

# Validate score ranges and identical-value ties

for metric, score in [
    ("recency", "r_score"),
    ("frequency", "f_score"),
    ("monetary", "m_score")
]:

    assert rfm[score].between(1, 5).all(), \
        f"Invalid scores detected in {score}"

    assert (
        rfm.groupby(metric)[score].nunique().max() == 1
    ), f"Inconsistent scoring ties in {score}"


# Validate combined RFM score

assert rfm["rfm_score"].between(3, 15).all(), \
    "Invalid combined RFM score"


# Validate customer classification

assert rfm["customer_segment"].notna().all(), \
    "Unclassified customers detected"

assert rfm["customer_segment"].nunique() == 7, \
    "Unexpected number of customer segments"


# Validate customer count reconciliation

assert segment_summary["customer_count"].sum() == len(rfm), \
    "Segment customer reconciliation failed"


# Validate order count reconciliation

assert segment_summary["total_orders"].sum() == len(delivered), \
    "Segment order reconciliation failed"


# Validate monetary reconciliation

assert abs(
    segment_summary["total_monetary"].sum()
    - rfm["monetary"].sum()
) < 0.01, "Segment monetary reconciliation failed"


# Validate repeat customer reconciliation

repeat_segments = [
    "Champions",
    "Active Repeat Customers",
    "At-Risk Repeat Customers"
]

repeat_segment_count = segment_summary.loc[
    segment_summary["customer_segment"].isin(
        repeat_segments
    ),
    "customer_count"
].sum()

assert repeat_segment_count == repeat_customers, \
    "Repeat customer reconciliation failed"


# Validate percentage totals

assert abs(
    segment_summary["customer_pct"].sum() - 100
) < 0.000001, "Customer percentage reconciliation failed"

assert abs(
    segment_summary["monetary_pct"].sum() - 100
) < 0.000001, "Monetary percentage reconciliation failed"


print("\n--- FINAL SEGMENTATION VALIDATION ---")

print("Total customers:", len(rfm))
print("Total segments:", rfm["customer_segment"].nunique())
print("Unclassified customers:",
      rfm["customer_segment"].isna().sum())

print("Repeat customers across segments:",
      repeat_segment_count)

print("Customer percentage total:",
      round(segment_summary["customer_pct"].sum(), 2))

print("Monetary percentage total:",
      round(segment_summary["monetary_pct"].sum(), 2))

print("\nAll segmentation validation checks passed.")

print("\nRFM customer segmentation completed successfully.")


# ============================================================
# 11. EXPORT FINAL RFM DATASETS
# ============================================================

customer_output = BASE_DIR / "olist_customer_rfm.csv"

summary_output = BASE_DIR / "olist_rfm_segment_summary.csv"


# Export customer-level RFM dataset

rfm.to_csv(
    customer_output,
    index=False,
    encoding="utf-8",
    float_format="%.2f"
)


# Export segment-level performance summary

segment_summary.round(2).to_csv(
    summary_output,
    index=False,
    encoding="utf-8"
)


print("\n--- RFM DATASET EXPORT ---")

print("Customer dataset:", customer_output.name)
print("Segment summary:", summary_output.name)

print("Export location:", BASE_DIR)


# ============================================================
# 12. VALIDATE EXPORTED DATASETS
# ============================================================

customer_export = pd.read_csv(
    customer_output,
    dtype={
        "customer_unique_id": str,
        "rfm_code": str
    }
)

summary_export = pd.read_csv(summary_output)


# Validate customer-level export

assert customer_export.shape == (len(rfm), 13), \
    "Unexpected customer export dimensions"

assert customer_export["customer_unique_id"].is_unique, \
    "Duplicate customers in exported dataset"

assert not customer_export.isna().any().any(), \
    "Missing values in customer export"

assert customer_export["frequency"].sum() == len(delivered), \
    "Exported order count mismatch"

assert abs(
    customer_export["monetary"].sum()
    - rfm["monetary"].sum()
) < 0.01, "Exported monetary value mismatch"


# Validate segment summary export

assert summary_export.shape == (7, 11), \
    "Unexpected segment summary dimensions"

assert summary_export["customer_count"].sum() == len(rfm), \
    "Exported customer count mismatch"

assert summary_export["total_orders"].sum() == len(delivered), \
    "Exported segment order count mismatch"

assert abs(
    summary_export["total_monetary"].sum()
    - rfm["monetary"].sum()
) < 0.01, "Exported segment monetary mismatch"


print("\n--- EXPORTED DATASET VALIDATION ---")

print("Customer dataset dimensions:",
      customer_export.shape)

print("Segment summary dimensions:",
      summary_export.shape)

print("Unique customers:",
      customer_export["customer_unique_id"].nunique())

print("Customer segments:",
      customer_export["customer_segment"].nunique())

print("Total delivered orders:",
      customer_export["frequency"].sum())

print(
    f"Total monetary value: "
    f"R${customer_export['monetary'].sum():,.2f}"
)

print("\nAll export validation checks passed.")


# ============================================================
# 13. PROJECT COMPLETION
# ============================================================

print("\n" + "=" * 60)

print("OLIST RFM CUSTOMER SEGMENTATION COMPLETED")

print("=" * 60)

print("Reference date:", reference_date.date())
print("Customers segmented:", len(rfm))
print("Customer segments:", rfm["customer_segment"].nunique())
print(f"Repeat purchase rate: {repeat_rate:.2f}%")
print(f"Total monetary value: R${rfm['monetary'].sum():,.2f}")

print("\nBoth RFM datasets are ready for Tableau Public.")

print("=" * 60)
