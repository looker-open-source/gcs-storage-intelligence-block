# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: March 24, 2025
# Modified Date: Dec 17, 2026
# Purpose: Explore for diagnosing dataset configuration and permission errors.
# --------------------------------------------------------------------------

include: "/views/*.view.lkml"

explore: error_attributes  {
  group_label: "GCS Storage Intelligence"
  label: "Dataset Configuration Errors"
  persist_with: storage_intelligence_metadata_datagroup
  description: "Diagnostic view for identifying and resolving errors encountered during the setup of GCP Storage Intelligence datasets. Includes regional metadata to pinpoint location-specific deployment failures."

  join: regions_information {
    type: left_outer
    sql_on: ${error_attributes.source_gcs_location} = ${regions_information.location} ;;
    relationship: many_to_one
  }

  # Quick Start Queries
  query: active_errors_by_case {
    label: "Active Configuration & IAM Errors by Error Case (Last 30 Days)"
    description: "[Platform Ops] Summarizes Storage Intelligence configuration and IAM errors grouped by error code, error case, and source GCS location."
    dimensions: [error_attributes.error_code, error_attributes.error_case, error_attributes.source_gcs_location]
    measures: [error_attributes.total_errors]
    filters: [error_attributes.error_date: "30 days"]
    sorts: [error_attributes.total_errors: desc]
    limit: 50
  }

  query: latest_errors_with_troubleshooting {
    label: "Latest Bucket & Project Errors with Troubleshooting Steps"
    description: "[Platform Ops] Lists recent configuration failures with the affected bucket name, detailed error message, and actionable remediation steps."
    dimensions: [error_attributes.error_time, error_attributes.error_case, error_attributes.source_gcs_location, error_attributes.bucket_error_record__bucket_name, error_attributes.error_message, error_attributes.troubleshooting]
    filters: [error_attributes.error_date: "30 days"]
    sorts: [error_attributes.error_time: desc]
    limit: 50
  }
}
