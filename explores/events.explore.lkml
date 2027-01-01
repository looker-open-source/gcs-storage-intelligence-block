# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: March 24, 2025
# Modified Date: Dec 17, 2026
# Purpose: Explore for Storage Intelligence dataset ingestion and system events.
# --------------------------------------------------------------------------

include: "/views/*.view.lkml"

explore: events {
  group_label: "GCS Storage Intelligence"
  label: "Dataset Ingestion Events"
  persist_with: storage_intelligence_activity_datagroup
  description: "System and ingestion event tracking for Storage Intelligence datasets, enriched with regional metadata to monitor snapshot generation, activity journals, and dataset readiness across locations."

  join: regions_information {
    type: left_outer
    sql_on: ${events.location} = ${regions_information.location} ;;
    relationship: many_to_one
  }

  # Quick Start Queries
  query: recent_snapshot_refreshes {
    label: "Recent Global & Regional Snapshot Refreshes (Last 14 Days)"
    description: "[Platform Ops] Shows the latest Storage Intelligence metadata and activity refresh events with event codes, regions, and refreshed view names."
    dimensions: [events.event_time, events.code_label, events.general_location, events.general_view_name]
    measures: [events.total_events]
    filters: [events.event_date: "14 days"]
    sorts: [events.event_time: desc]
    limit: 50
  }

  query: daily_ingestion_health_summary {
    label: "Daily Ingestion Health Summary by Event Type (Last 30 Days)"
    description: "[Platform Ops] Summarizes daily global snapshot completions (eventCode 2), regional metadata refreshes, and regional activity journal refreshes over the last 30 days."
    dimensions: [events.event_date]
    measures: [events.total_global_metadata_events, events.total_single_region_metadata_events, events.total_single_region_activity_events, events.total_events]
    filters: [events.event_date: "30 days"]
    sorts: [events.event_date: desc]
    limit: 30
  }
}
