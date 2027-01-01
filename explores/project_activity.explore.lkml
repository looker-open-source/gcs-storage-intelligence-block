# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Feb 12, 2026
# Modified Date: Dec 17, 2026
# Purpose: Explore for project-level aggregated activity, operations, and error status.
# --------------------------------------------------------------------------

include: "/views/*.view.lkml"

explore: project_activity {
  group_label: "GCS Storage Intelligence"
  label: "Project Activity"
  persist_with: storage_intelligence_activity_datagroup
  description: "Aggregated project activity metrics enriched with project metadata. Includes all possible error and status dimensions for standardized performance and compliance tracking."

  # Guard against accidental 90-day full-history scans in ad-hoc Explores when no date filter is specified
  conditionally_filter: {
    filters: [project_activity.snapshot_start_date: "14 days"]
    unless: [
      project_activity.analysis_date_filter,
      project_activity.snapshot_start_raw,
      project_activity.snapshot_start_time,
      project_activity.snapshot_start_week,
      project_activity.snapshot_start_month,
      project_activity.snapshot_start_quarter,
      project_activity.snapshot_start_year,
      project_activity.snapshot_end_raw,
      project_activity.snapshot_end_time,
      project_activity.snapshot_end_date,
      project_activity.snapshot_end_week,
      project_activity.snapshot_end_month,
      project_activity.snapshot_end_quarter,
      project_activity.snapshot_end_year
    ]
  }

  # Prune BigQuery partitions to Current + Previous PoP window whenever analysis_date_filter is active
  sql_always_where:
    {% if project_activity.analysis_date_filter._is_filtered %}
      (
        {% condition project_activity.analysis_date_filter %} ${project_activity.snapshot_start_raw} {% endcondition %}
        OR (
          ${project_activity.snapshot_start_raw} >= TIMESTAMP_SUB(
            CAST({% date_start project_activity.analysis_date_filter %} AS TIMESTAMP),
            INTERVAL TIMESTAMP_DIFF(
              CAST({% date_end project_activity.analysis_date_filter %} AS TIMESTAMP),
              CAST({% date_start project_activity.analysis_date_filter %} AS TIMESTAMP),
              SECOND
            ) SECOND
          )
          AND ${project_activity.snapshot_start_raw} < CAST({% date_start project_activity.analysis_date_filter %} AS TIMESTAMP)
        )
      )
    {% else %}
      1=1
    {% endif %} ;;

  join: project_attributes {
    type: left_outer
    sql_on: ${project_activity.project} = ${project_attributes.project} ;;
    relationship: many_to_one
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
  query: top_projects_by_requests_and_egress {
    label: "Top Projects by Requests & Data Egress (Last 30 Days)"
    description: "[FinOps] Ranks GCP projects by total data egress, ingress, request volume, and overall error rate over the last 30 days."
    dimensions: [project_attributes.project_id, project_attributes.project_name]
    measures: [project_activity.total_requests, project_activity.total_data_egress, project_activity.total_data_ingress, project_activity.error_rate]
    filters: [project_activity.snapshot_start_date: "30 days"]
    sorts: [project_activity.total_data_egress: desc]
    limit: 25
  }

  query: daily_project_request_and_error_trend {
    label: "Daily Request & Error Rate Trend Across Projects (Last 14 Days)"
    description: "[SRE] Displays daily total requests broken down into 2xx successes, 4xx client errors, 5xx server errors, and overall error rate over the last 14 days."
    dimensions: [project_activity.snapshot_start_date]
    measures: [project_activity.total_requests, project_activity.total_success_responses, project_activity.total_client_error_responses, project_activity.total_server_error_responses, project_activity.error_rate]
    filters: [project_activity.snapshot_start_date: "14 days"]
    sorts: [project_activity.snapshot_start_date: desc]
    limit: 14
  }

  query: pop_project_traffic_and_error_delta {
    label: "Period-over-Period Project Traffic & Error Delta (14d vs Prior 14d)"
    description: "[FinOps / SRE] Compares project-level requests, egress, and error rates over the last 14 days vs. the prior 14-day period using analysis_date_filter."
    dimensions: [project_attributes.project_id]
    measures: [project_activity.total_requests_current, project_activity.total_requests_previous, project_activity.total_requests_pop_change, project_activity.total_data_egress_pop_change, project_activity.error_rate_pop_change]
    filters: [project_activity.analysis_date_filter: "14 days"]
    sorts: [project_activity.total_requests_current: desc]
    limit: 25
  }
}
