# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: November 15, 2025
# Modified Date: Dec 17, 2026
# Purpose: Explore for historical bucket-level metadata snapshots over time.
# --------------------------------------------------------------------------

include: "/views/*.view.lkml"

explore: bucket_attributes_history {
  group_label: "GCS Storage Intelligence"
  label: "Bucket Attributes History"
  persist_with: storage_intelligence_metadata_datagroup
  description: "Historic bucket-level metadata joined with project attributes. This view preserves the state of bucket settings over time for longitudinal analysis."

  join: bucket_history_top_rank_aux {
    type: left_outer
    relationship: many_to_one
    sql_on: ${bucket_attributes_history.bucket_name} = ${bucket_history_top_rank_aux.bucket_name} ;;
  }

  join: project_attributes {
    type: left_outer
    sql_on: ${bucket_attributes_history.project} =  ${project_attributes.project};;
    relationship: many_to_one
  }

  # Quick Start Queries
  query: daily_total_storage_and_object_growth {
    label: "Daily Total Storage & Object Growth Trend (Last 30 Days)"
    description: "[FinOps] Tracks daily aggregate storage size and total object count across all buckets over the last 30 days."
    dimensions: [bucket_attributes_history.snapshot_date]
    measures: [bucket_attributes_history.total_storage_size, bucket_attributes_history.object_sum]
    filters: [bucket_attributes_history.snapshot_date: "30 days"]
    sorts: [bucket_attributes_history.snapshot_date: desc]
    limit: 30
  }

  query: daily_storage_trend_by_storage_class {
    label: "Daily Storage Trend by Storage Class (Last 30 Days)"
    description: "[FinOps] Pivots daily total storage size across GCS Storage Classes over the last 30 days to visualize tier transitions."
    dimensions: [bucket_attributes_history.snapshot_date, bucket_attributes_history.storage_class]
    pivots: [bucket_attributes_history.storage_class]
    measures: [bucket_attributes_history.total_storage_size]
    filters: [bucket_attributes_history.snapshot_date: "30 days"]
    sorts: [bucket_attributes_history.snapshot_date: desc]
    limit: 30
  }

  query: historical_storage_growth_by_project {
    label: "Historical Storage Growth by Project (Last 30 Days)"
    description: "[FinOps] Tracks daily storage size and object counts per GCP project over the last 30 days to identify fast-growing workloads."
    dimensions: [bucket_attributes_history.snapshot_date, project_attributes.project_id]
    measures: [bucket_attributes_history.total_storage_size, bucket_attributes_history.object_sum]
    filters: [bucket_attributes_history.snapshot_date: "30 days"]
    sorts: [bucket_attributes_history.snapshot_date: desc]
    limit: 100
  }
}
