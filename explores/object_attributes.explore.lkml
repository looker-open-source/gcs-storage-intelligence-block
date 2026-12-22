# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: March 24, 2025
# Modified Date: Dec 17, 2026
# Purpose: Explore for latest object-level inventory, storage classes, and security insights.
# --------------------------------------------------------------------------

include: "/views/*.view.lkml"

explore: object_attributes {
  group_label: "GCS Storage Intelligence"
  label: "Object Attributes (Latest Snapshot)"
  persist_with: storage_intelligence_metadata_datagroup
  description: "Detailed inventory of storage objects. Ideal for auditing object distribution across storage classes, verifying regional placement, and performing deep-dives into bucket contents at the project level."

  join: regions_information {
    type: left_outer
    sql_on: ${object_attributes.location} = ${regions_information.location} ;;
    relationship: many_to_one
  }

  join: project_attributes {
    type: left_outer
    sql_on: ${object_attributes.project} = ${project_attributes.project} ;;
    relationship: many_to_one
  }

  # Quick Start Queries
  query: public_read_objects_inventory {
    label: "Public-Read Objects Inventory"
    description: "[SecOps] Lists individual objects flagged with PUBLIC read access, ordered by object size for immediate security triage."
    dimensions: [project_attributes.project_id, object_attributes.bucket_name, object_attributes.object_name, object_attributes.storage_class, object_attributes.size, object_attributes.object_encryption_type_formatted]
    filters: [object_attributes.read_public_access: "PUBLIC"]
    sorts: [object_attributes.size: desc]
    limit: 100
  }

  query: storage_by_class_and_object_status {
    label: "Storage Footprint by Storage Class & Object Status"
    description: "[FinOps] Breaks down object count, total size, and average size across Storage Classes and Live vs. Noncurrent vs. Soft-deleted states."
    dimensions: [object_attributes.storage_class, object_attributes.object_status]
    measures: [object_attributes.object_count, object_attributes.total_storage_size, object_attributes.average_storage_size]
    sorts: [object_attributes.total_storage_size: desc]
    limit: 50
  }

  query: largest_soft_deleted_objects {
    label: "Top 50 Largest Soft-Deleted Objects Pending Purge"
    description: "[FinOps] Identifies the 50 largest soft-deleted objects still incurring storage charges along with remaining days until permanent deletion."
    dimensions: [project_attributes.project_id, object_attributes.bucket_name, object_attributes.object_name, object_attributes.days_until_hard_deletion, object_attributes.size]
    filters: [object_attributes.soft_deleted_objects: "Yes"]
    sorts: [object_attributes.size: desc]
    limit: 50
  }

  query: cold_aging_standard_objects {
    label: "Cold / Aging Standard Objects (>180 Days Old)"
    description: "[FinOps] Finds live STANDARD-class objects older than 180 days grouped by bucket to uncover Nearline/Coldline/Archive lifecycle savings."
    dimensions: [project_attributes.project_id, object_attributes.bucket_name, object_attributes.storage_class]
    measures: [object_attributes.object_count, object_attributes.total_storage_size, object_attributes.average_storage_size]
    filters: [object_attributes.storage_class: "STANDARD", object_attributes.object_age: ">180", object_attributes.live_objects: "Yes"]
    sorts: [object_attributes.total_storage_size: desc]
    limit: 50
  }

  query: storage_breakdown_by_file_extension {
    label: "Object Storage Breakdown by File Extension"
    description: "[Data Governance] Aggregates object counts and storage footprint by file extension and MIME content-type prefix."
    dimensions: [object_attributes.file_extension, object_attributes.content_type_prefix]
    measures: [object_attributes.object_count, object_attributes.total_storage_size, object_attributes.average_storage_size]
    sorts: [object_attributes.total_storage_size: desc]
    limit: 30
  }
}
