# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Oct 5, 2026
# Modified Date: Dec 17, 2026
# Purpose: Explore for GCS object contexts and extended metadata catalog.
# --------------------------------------------------------------------------

include: "/views/*.view.lkml"

explore: object_contexts_catalog {
  group_label: "GCS Storage Intelligence"
  label: "Object Contexts Catalog"
  persist_with: storage_intelligence_metadata_datagroup
  description: "Comprehensive catalog of object-level context annotations and extended data payloads, joined with project attributes and regional metadata. Use this explore to audit custom key-value tags, inspect extended data annotations, and track context adoption across buckets and projects."

  join: regions_information {
    type: left_outer
    sql_on: ${object_contexts_catalog.location} = ${regions_information.location} ;;
    relationship: many_to_one
  }

  join: project_attributes {
    type: left_outer
    sql_on: ${object_contexts_catalog.project} = ${project_attributes.project} ;;
    relationship: many_to_one
  }

  join: object_contexts_catalog__contexts {
    view_label: "Object Contexts"
    sql: LEFT JOIN UNNEST(${object_contexts_catalog.contexts}) AS object_contexts_catalog__contexts ;;
    relationship: one_to_many
  }

  join: object_context_attributes_aux {
    view_label: "Tagged Object Attributes (Aux)"
    type: left_outer
    sql_on: ${object_contexts_catalog.primary_key} = ${object_context_attributes_aux.primary_key} ;;
    relationship: one_to_one
  }

  # Quick Start Queries
  query: top_context_keys_and_values {
    label: "Top Object Context Keys & Value Distribution"
    description: "[Data Governance] Ranks the most frequent object context key-value annotations and affected object counts across the catalog."
    dimensions: [object_contexts_catalog__contexts.key, object_contexts_catalog__contexts.value]
    measures: [object_contexts_catalog__contexts.total_contexts, object_contexts_catalog.object_count]
    sorts: [object_contexts_catalog__contexts.total_contexts: desc]
    limit: 50
  }

  query: buckets_by_annotated_objects {
    label: "Buckets with Highest Annotated Object & Extended Data Counts"
    description: "[Data Governance] Summarizes annotated object counts, total context entries, and objects carrying extended JSON payloads by bucket."
    dimensions: [project_attributes.project_id, object_contexts_catalog.bucket_name, object_contexts_catalog.location]
    measures: [object_contexts_catalog.object_count, object_contexts_catalog.total_contexts, object_contexts_catalog.total_objects_with_extended_data]
    sorts: [object_contexts_catalog.total_contexts: desc]
    limit: 30
  }

  query: objects_with_extended_json_payloads {
    label: "Objects Carrying Extended JSON Data Payloads"
    description: "[Data Governance] Lists objects that contain structured extendedData JSON payloads along with their context keys and latest catalog update date."
    dimensions: [project_attributes.project_id, object_contexts_catalog.bucket_name, object_contexts_catalog.object_name, object_contexts_catalog.context_keys_summary, object_contexts_catalog.context_count_per_object, object_contexts_catalog.catalog_updated_date]
    filters: [object_contexts_catalog.has_extended_data: "Yes"]
    sorts: [object_contexts_catalog.context_count_per_object: desc]
    limit: 50
  }
}
