# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Feb 12, 2026
# Modified Date: Dec 17, 2026
# Purpose: Explore for granular object-level API event logs and request latency.
# --------------------------------------------------------------------------

include: "/views/*.view.lkml"

explore: object_events {
  group_label: "GCS Storage Intelligence"
  label: "Object Events"
  persist_with: storage_intelligence_activity_datagroup
  description: "Object-level API event tracking, including creation, update, and deletion requests. Maps operational actions to project attributes for cross-functional usage analysis."

  # Guard against accidental 90-day full-history scans in ad-hoc Explores when no date filter is specified
  conditionally_filter: {
    filters: [object_events.request_completion_date: "7 days"]
    unless: [
      object_events.analysis_date_filter,
      object_events.request_completion_raw,
      object_events.request_completion_time,
      object_events.request_completion_week,
      object_events.request_completion_month,
      object_events.request_completion_quarter,
      object_events.request_completion_year
    ]
  }

  # Prune BigQuery partitions to Current + Previous PoP window whenever analysis_date_filter is active
  sql_always_where:
    {% if object_events.analysis_date_filter._is_filtered %}
      (
        {% condition object_events.analysis_date_filter %} ${object_events.request_completion_raw} {% endcondition %}
        OR (
          ${object_events.request_completion_raw} >= TIMESTAMP_SUB(
            CAST({% date_start object_events.analysis_date_filter %} AS TIMESTAMP),
            INTERVAL TIMESTAMP_DIFF(
              CAST({% date_end object_events.analysis_date_filter %} AS TIMESTAMP),
              CAST({% date_start object_events.analysis_date_filter %} AS TIMESTAMP),
              SECOND
            ) SECOND
          )
          AND ${object_events.request_completion_raw} < CAST({% date_start object_events.analysis_date_filter %} AS TIMESTAMP)
        )
      )
    {% else %}
      1=1
    {% endif %} ;;

  join: project_attributes {
    type: left_outer
    sql_on: ${object_events.project} = ${project_attributes.project} ;;
    relationship: many_to_one
  }

  # Quick Start Queries
  query: slowest_buckets_by_p95_latency {
    label: "Slowest Buckets by P95 & Average Latency (Last 7 Days)"
    description: "[SRE] Ranks buckets by 95th-percentile and average request processing latency (ms) across object API operations over the last 7 days."
    dimensions: [project_attributes.project_id, object_events.bucket_name, object_events.location]
    measures: [object_events.ninety_five_percentile_request_time, object_events.average_latency_ms, object_events.total_requests]
    filters: [object_events.request_completion_date: "7 days"]
    sorts: [object_events.ninety_five_percentile_request_time: desc]
    limit: 25
  }

  query: error_breakdown_by_reason_and_method {
    label: "429 & Error Breakdown by Reason & HTTP Method (Last 7 Days)"
    description: "[SRE] Breaks down failed object API requests by bucket, HTTP method, response status code, and error reason over the last 7 days."
    dimensions: [object_events.bucket_name, object_events.request_http_method, object_events.response_status, object_events.error_reason]
    measures: [object_events.total_errors]
    filters: [object_events.request_completion_date: "7 days", object_events.is_error_request: "Yes"]
    sorts: [object_events.total_errors: desc]
    limit: 50
  }

  query: daily_object_creation_vs_deletion {
    label: "Daily Object Creation vs. Deletion Volume (Last 14 Days)"
    description: "[Platform Ops] Tracks daily PUT, POST, and DELETE request counts alongside created vs. deleted storage volume over the last 14 days."
    dimensions: [object_events.request_completion_date]
    measures: [object_events.total_put_requests, object_events.total_post_requests, object_events.total_delete_requests, object_events.total_created_storage_size, object_events.total_deleted_storage_size]
    filters: [object_events.request_completion_date: "14 days"]
    sorts: [object_events.request_completion_date: desc]
    limit: 14
  }

  query: pop_p95_latency_and_error_regression {
    label: "Period-over-Period P95 Latency & Error Regression (7d vs Prior 7d)"
    description: "[SRE] Compares bucket P95 latency and total errors over the last 7 days against the prior 7-day baseline using analysis_date_filter."
    dimensions: [object_events.bucket_name]
    measures: [object_events.ninety_five_percentile_request_time_current, object_events.ninety_five_percentile_request_time_previous, object_events.ninety_five_percentile_request_time_pop_change, object_events.total_errors_pop_change]
    filters: [object_events.analysis_date_filter: "7 days"]
    sorts: [object_events.ninety_five_percentile_request_time_current: desc]
    limit: 25
  }
}
