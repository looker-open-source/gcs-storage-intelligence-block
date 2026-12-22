# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: March 24, 2025
# Modified Date: Dec 17, 2026
# Purpose: Explore for latest bucket attributes, regional metadata, and context coverage.
# --------------------------------------------------------------------------

include: "/views/*.view.lkml"

explore: bucket_attributes {
  group_label: "GCS Storage Intelligence"
  label: "Bucket Attributes (Latest Snapshot)"
  persist_with: storage_intelligence_metadata_datagroup
  description: "A comprehensive view of the latest bucket-level attributes, mapping each bucket to its physical region, parent project, and pre-aggregated filtered object context counts for cross-functional metadata and context coverage reporting."

  join: regions_information {
    type: left_outer
    sql_on: ${bucket_attributes.location} = ${regions_information.location} ;;
    relationship: many_to_one
  }

  join: project_attributes {
    type: left_outer
    sql_on: ${bucket_attributes.project} = ${project_attributes.project} ;;
    relationship: many_to_one
  }

  join: object_contexts_catalog__filtered_contexts {
    view_label: "Filtered Context Counts"
    type: left_outer
    sql_on: ${bucket_attributes.bucket_name} = ${object_contexts_catalog__filtered_contexts.bucket_name} ;;
    relationship: one_to_one
  }

  # Quick Start Queries
  query: top_25_largest_buckets {
    label: "Top 25 Largest Buckets"
    description: "[FinOps] Ranks the 25 largest Cloud Storage buckets by total storage size and object count across projects."
    dimensions: [project_attributes.project_id, bucket_attributes.bucket_name, bucket_attributes.location, bucket_attributes.storage_class]
    measures: [bucket_attributes.object_sum, bucket_attributes.total_storage_size]
    sorts: [bucket_attributes.total_storage_size: desc]
    limit: 25
  }

  query: unoptimized_standard_buckets {
    label: "Unoptimized Standard Buckets (No Lifecycle & No Autoclass)"
    description: "[FinOps] Identifies high-volume STANDARD storage buckets that have neither Lifecycle Management nor Autoclass enabled."
    dimensions: [project_attributes.project_id, bucket_attributes.bucket_name, bucket_attributes.location, bucket_attributes.storage_class]
    measures: [bucket_attributes.total_storage_size, bucket_attributes.object_sum]
    filters: [bucket_attributes.storage_class: "STANDARD", bucket_attributes.lifecycle: "No", bucket_attributes.enabled: "No"]
    sorts: [bucket_attributes.total_storage_size: desc]
    limit: 50
  }

  query: public_access_and_ubla_posture {
    label: "Public Access & Non-UBLA Security Posture"
    description: "[SecOps] Surfaces buckets where Public Access Prevention is not enforced alongside Uniform Bucket-Level Access and default encryption posture."
    dimensions: [project_attributes.project_id, bucket_attributes.bucket_name, bucket_attributes.location, bucket_attributes.public_access_prevention, bucket_attributes.uniform_bucket_level_access_status, bucket_attributes.bucket_default_encryption]
    measures: [bucket_attributes.total_storage_size]
    filters: [bucket_attributes.public_access_prevention: "-enforced"]
    sorts: [bucket_attributes.total_storage_size: desc]
    limit: 50
  }

  query: encryption_and_retention_by_region {
    label: "Encryption & Retention Compliance by Region"
    description: "[SecOps] Summarizes bucket counts and storage footprint by region, default encryption type (GMEK/CMEK), and soft-delete protection status."
    dimensions: [bucket_attributes.location, bucket_attributes.bucket_default_encryption, bucket_attributes.soft_delete_status]
    measures: [bucket_attributes.bucket_count, bucket_attributes.total_storage_size]
    sorts: [bucket_attributes.total_storage_size: desc]
    limit: 50
  }

  query: buckets_by_object_context_coverage {
    label: "Buckets Ranked by Object Context Coverage"
    description: "[Data Governance] Highlights buckets with the highest object context annotation coverage percentage alongside total objects and storage size."
    dimensions: [project_attributes.project_id, bucket_attributes.bucket_name, bucket_attributes.location]
    measures: [bucket_attributes.object_sum, bucket_attributes.context_coverage, bucket_attributes.total_storage_size]
    sorts: [bucket_attributes.context_coverage: desc]
    limit: 50
  }
}
