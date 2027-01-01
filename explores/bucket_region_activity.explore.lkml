# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Feb 12, 2026
# Modified Date: Dec 17, 2026
# Purpose: Explore for cross-region bucket activity and regional egress analysis.
# --------------------------------------------------------------------------

include: "/views/*.view.lkml"

explore: bucket_region_activity {
  group_label: "GCS Storage Intelligence"
  label: "Bucket Region Activity"
  persist_with: storage_intelligence_activity_datagroup
  description: "A comprehensive view of regional bucket activity contrasted with total bucket metrics. Use this to analyze performance trends relative to overall storage volume and project-level ownership."

  # Guard against accidental 90-day full-history scans in ad-hoc Explores when no date filter is specified
  conditionally_filter: {
    filters: [bucket_region_activity.snapshot_start_date: "14 days"]
    unless: [
      bucket_region_activity.analysis_date_filter,
      bucket_region_activity.snapshot_start_raw,
      bucket_region_activity.snapshot_start_time,
      bucket_region_activity.snapshot_start_week,
      bucket_region_activity.snapshot_start_month,
      bucket_region_activity.snapshot_start_quarter,
      bucket_region_activity.snapshot_start_year,
      bucket_region_activity.snapshot_end_raw,
      bucket_region_activity.snapshot_end_time,
      bucket_region_activity.snapshot_end_date,
      bucket_region_activity.snapshot_end_week,
      bucket_region_activity.snapshot_end_month,
      bucket_region_activity.snapshot_end_quarter,
      bucket_region_activity.snapshot_end_year
    ]
  }

  # Prune BigQuery partitions to Current + Previous PoP window whenever analysis_date_filter is active
  sql_always_where:
    {% if bucket_region_activity.analysis_date_filter._is_filtered %}
      (
        {% condition bucket_region_activity.analysis_date_filter %} ${bucket_region_activity.snapshot_start_raw} {% endcondition %}
        OR (
          ${bucket_region_activity.snapshot_start_raw} >= TIMESTAMP_SUB(
            CAST({% date_start bucket_region_activity.analysis_date_filter %} AS TIMESTAMP),
            INTERVAL TIMESTAMP_DIFF(
              CAST({% date_end bucket_region_activity.analysis_date_filter %} AS TIMESTAMP),
              CAST({% date_start bucket_region_activity.analysis_date_filter %} AS TIMESTAMP),
              SECOND
            ) SECOND
          )
          AND ${bucket_region_activity.snapshot_start_raw} < CAST({% date_start bucket_region_activity.analysis_date_filter %} AS TIMESTAMP)
        )
      )
    {% else %}
      1=1
    {% endif %} ;;

  join: bucket_totals_summary {
    type: left_outer
    relationship: many_to_one
    sql_on: ${bucket_region_activity.bucket_name} =  ${bucket_totals_summary.bucket_name};;
  }

  join: project_attributes {
    type: left_outer
    relationship: many_to_one
    sql_on: ${bucket_region_activity.project} = ${project_attributes.project} ;;
  }

  # Quick Start Queries
  query: top_cross_region_egress_corridors {
    label: "Top Cross-Region & External Egress Corridors (Last 30 Days)"
    description: "[FinOps] Ranks cross-region bucket-to-caller corridors by data egress, ingress, and share of each bucket's total traffic over the last 30 days."
    dimensions: [bucket_region_activity.bucket_name, bucket_region_activity.bucket_location, bucket_region_activity.request_location]
    measures: [bucket_region_activity.total_data_egress, bucket_region_activity.total_data_ingress, bucket_region_activity.traffic_percentage]
    filters: [bucket_region_activity.snapshot_start_date: "30 days", bucket_region_activity.is_cross_region: "Yes"]
    sorts: [bucket_region_activity.total_data_egress: desc]
    limit: 30
  }

  query: cross_region_vs_same_region_split {
    label: "Cross-Region vs. Same-Region Traffic Split by Bucket Location"
    description: "[FinOps] Summarizes bucket counts, egress, and ingress split by same-region vs. cross-region traffic for each bucket location over the last 30 days."
    dimensions: [bucket_region_activity.bucket_location, bucket_region_activity.is_cross_region]
    measures: [bucket_region_activity.total_buckets, bucket_region_activity.total_data_egress, bucket_region_activity.total_data_ingress]
    filters: [bucket_region_activity.snapshot_start_date: "30 days"]
    sorts: [bucket_region_activity.total_data_egress: desc]
    limit: 50
  }

  query: pop_cross_region_egress_shift {
    label: "Period-over-Period Cross-Region Egress Shift (14d vs Prior 14d)"
    description: "[FinOps] Tracks changes in cross-region data egress over the last 14 days vs. the prior 14 days using analysis_date_filter to detect new network egress spikes."
    dimensions: [bucket_region_activity.bucket_name, bucket_region_activity.bucket_location, bucket_region_activity.request_location]
    measures: [bucket_region_activity.total_data_egress_current, bucket_region_activity.total_data_egress_previous, bucket_region_activity.total_data_egress_pop_change]
    filters: [bucket_region_activity.analysis_date_filter: "14 days", bucket_region_activity.is_cross_region: "Yes"]
    sorts: [bucket_region_activity.total_data_egress_current: desc]
    limit: 25
  }
}
