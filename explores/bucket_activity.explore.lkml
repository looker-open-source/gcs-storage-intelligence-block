# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Feb 12, 2026
# Modified Date: Dec 17, 2026
# Purpose: Explore for bucket-level activity, traffic volume, and top prefix hotspots.
# --------------------------------------------------------------------------

include: "/views/*.view.lkml"

explore: bucket_activity {
  group_label: "GCS Storage Intelligence"
  label: "Bucket Activity"
  persist_with: storage_intelligence_activity_datagroup
  description: "Comprehensive view of storage bucket performance, including project metadata, top error prefixes (429s), and traffic volume (bytes/operations). Use this to analyze usage patterns and troubleshoot client errors across projects."

  # Guard against accidental 90-day full-history scans in ad-hoc Explores when no date filter is specified
  conditionally_filter: {
    filters: [bucket_activity.snapshot_start_date: "14 days"]
    unless: [
      bucket_activity.analysis_date_filter,
      bucket_activity.snapshot_start_raw,
      bucket_activity.snapshot_start_time,
      bucket_activity.snapshot_start_week,
      bucket_activity.snapshot_start_month,
      bucket_activity.snapshot_start_quarter,
      bucket_activity.snapshot_start_year,
      bucket_activity.snapshot_end_raw,
      bucket_activity.snapshot_end_time,
      bucket_activity.snapshot_end_date,
      bucket_activity.snapshot_end_week,
      bucket_activity.snapshot_end_month,
      bucket_activity.snapshot_end_quarter,
      bucket_activity.snapshot_end_year
    ]
  }

  # Prune BigQuery partitions to Current + Previous PoP window whenever analysis_date_filter is active
  sql_always_where:
    {% if bucket_activity.analysis_date_filter._is_filtered %}
      (
        {% condition bucket_activity.analysis_date_filter %} ${bucket_activity.snapshot_start_raw} {% endcondition %}
        OR (
          ${bucket_activity.snapshot_start_raw} >= TIMESTAMP_SUB(
            CAST({% date_start bucket_activity.analysis_date_filter %} AS TIMESTAMP),
            INTERVAL TIMESTAMP_DIFF(
              CAST({% date_end bucket_activity.analysis_date_filter %} AS TIMESTAMP),
              CAST({% date_start bucket_activity.analysis_date_filter %} AS TIMESTAMP),
              SECOND
            ) SECOND
          )
          AND ${bucket_activity.snapshot_start_raw} < CAST({% date_start bucket_activity.analysis_date_filter %} AS TIMESTAMP)
        )
      )
    {% else %}
      1=1
    {% endif %} ;;

  join: project_attributes {
    type: left_outer
    sql_on: ${bucket_activity.project} = ${project_attributes.project} ;;
    relationship: many_to_one
  }

  join: bucket_activity__top_prefixes_429_errors {
    view_label: "Top 429 Error Prefixes"
    sql: LEFT JOIN UNNEST(${bucket_activity.top_prefixes_429_errors}) AS bucket_activity__top_prefixes_429_errors ;;
    relationship: one_to_many
  }

  join: bucket_activity__top_prefixes_request_bytes {
    view_label: "Top Prefixes Request Bytes"
    sql: LEFT JOIN UNNEST(${bucket_activity.top_prefixes_request_bytes}) AS bucket_activity__top_prefixes_request_bytes;;
    relationship: one_to_many
  }

  join: bucket_activity__top_prefixes_response_bytes {
    view_label: "Top Prefixes Response Bytes"
    sql: LEFT JOIN UNNEST(${bucket_activity.top_prefixes_response_bytes}) AS  bucket_activity__top_prefixes_response_bytes;;
    relationship: one_to_many
  }

  join: bucket_activity__top_prefixes_highest_operations {
    view_label: "Top Prefixes Highest Operations"
    sql: LEFT JOIN UNNEST(${bucket_activity.top_prefixes_highest_operations}) AS bucket_activity__top_prefixes_highest_operations;;
    relationship: one_to_many
  }

  join: client_error_status {
    type: cross
    sql_on: 1 = 1 ;;
    relationship: one_to_many
  }

  join: status_values {
    type: cross
    sql_on: 1 = 1 ;;
    relationship: one_to_many
  }

  # Quick Start Queries
  query: top_buckets_by_data_egress {
    label: "Top 25 Buckets by Data Egress (Last 30 Days)"
    description: "[FinOps] Ranks the 25 highest-egress buckets over the last 30 days alongside ingress volume and total request counts."
    dimensions: [project_attributes.project_id, bucket_activity.bucket_name, bucket_activity.location]
    measures: [bucket_activity.total_data_egress, bucket_activity.total_data_ingress, bucket_activity.total_requests]
    filters: [bucket_activity.snapshot_start_date: "30 days"]
    sorts: [bucket_activity.total_data_egress: desc]
    limit: 25
  }

  query: buckets_with_429_throttling_and_errors {
    label: "Buckets with Highest 429 Throttling & Error Rates (Last 14 Days)"
    description: "[SRE] Pinpoints buckets experiencing 429 rate-limit throttling, 5xx server errors, and elevated overall error rates over the last 14 days."
    dimensions: [project_attributes.project_id, bucket_activity.bucket_name, bucket_activity.location]
    measures: [bucket_activity.total_429_error_responses, bucket_activity.total_server_error_responses, bucket_activity.error_rate, bucket_activity.total_requests]
    filters: [bucket_activity.snapshot_start_date: "14 days"]
    sorts: [bucket_activity.total_429_error_responses: desc]
    limit: 25
  }

  query: hotspot_prefixes_causing_429_errors {
    label: "Hotspot Prefixes Causing 429 Errors (Last 14 Days)"
    description: "[SRE] Unnests top bucket prefixes driving HTTP 429 Too Many Requests throttling over the last 14 days to guide key-sharding fixes."
    dimensions: [bucket_activity.bucket_name, bucket_activity__top_prefixes_429_errors.prefix]
    measures: [bucket_activity__top_prefixes_429_errors.total_errors]
    filters: [bucket_activity.snapshot_start_date: "14 days", bucket_activity__top_prefixes_429_errors.total_errors: ">0"]
    sorts: [bucket_activity__top_prefixes_429_errors.total_errors: desc]
    limit: 30
  }

  query: pop_egress_and_request_surge {
    label: "Period-over-Period Egress & Request Surge (14d vs Prior 14d)"
    description: "[FinOps / SRE] Compares each bucket's egress and request volume over the last 14 days against the immediately preceding 14-day period using analysis_date_filter."
    dimensions: [project_attributes.project_id, bucket_activity.bucket_name]
    measures: [bucket_activity.total_data_egress_current, bucket_activity.total_data_egress_previous, bucket_activity.total_data_egress_pop_change, bucket_activity.total_requests_pop_change]
    filters: [bucket_activity.analysis_date_filter: "14 days"]
    sorts: [bucket_activity.total_data_egress_current: desc]
    limit: 25
  }
}
