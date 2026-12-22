# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Oct 5, 2026
# Modified Date: Dec 3, 2026
# Purpose: Unnested view for object contexts records.
# --------------------------------------------------------------------------

view: object_contexts_catalog__contexts {

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Primary Key -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: primary_key {
    label: "Context primary key"
    hidden: yes
    primary_key: yes
    type: string
    sql: CONCAT(COALESCE(${object_contexts_catalog.primary_key}, ''), '_', COALESCE(${TABLE}.key, '')) ;;
    description: "A composite primary key uniquely identifying each context record per object version."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: extended_data {
    label: "Extended data"
    type: string
    sql: IF(${TABLE}.extendedData IS NOT NULL, TO_JSON_STRING(${TABLE}.extendedData), NULL) ;;
    description: "Extended data associated with the context, serialized from BigQuery JSON to string while preserving SQL NULLs."
  }

  dimension: key {
    label: "Context key"
    type: string
    sql: ${TABLE}.key ;;
    drill_fields: [value, object_contexts_catalog.bucket_name]
    description: "The key of the context entry."
  }

  dimension: value {
    label: "Context value"
    type: string
    sql: ${TABLE}.value ;;
    description: "The value of the context entry."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Extra Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: key_value {
    label: "Context key:value"
    type: string
    sql: CONCAT(${key}, ':', ${value}) ;;
    description: "A concatenated string of the context key and its corresponding value, formatted as 'key:value'. Useful for visualizing and counting objects by unique key-value pairs."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimension Groups --------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension_group: catalog_updated {
    group_label: "Catalog updated time"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${object_contexts_catalog.catalog_updated_raw} ;;
    description: "Timestamp when the catalog was updated (sourced from the parent object_contexts_catalog view)."
  }

  dimension_group: context_creation {
    group_label: "Context creation time"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.contextCreationTime ;;
    description: "Timestamp when the context was created."
  }

  dimension_group: context_update {
    group_label: "Context update time"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.contextUpdateTime ;;
    description: "Timestamp when the context was last updated."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: total_contexts {
    label: "Total contexts"
    type: count
    drill_fields: [context_detail*]
    value_format_name: decimal_0
    link: {
      label: "Top 15 Context Keys by Tag Count (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_contexts_catalog__contexts.total_contexts\":\"#E574B1\"},\"defaults_version\":1}' %}{{ drill_contexts_by_key._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_contexts_catalog__contexts.total_contexts+desc&limit=15"
    }
    link: {
      label: "Daily Context Creation Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_contexts_catalog__contexts.total_contexts\":\"#AD7FE6\"},\"defaults_version\":1}' %}{{ drill_contexts_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_contexts_catalog__contexts.context_creation_date+asc&limit=90"
    }
    description: "The total number of context entries."
  }

  measure: total_contexts_with_keys {
    label: "Total contexts with keys"
    type: count_distinct
    sql: ${key} ;;
    drill_fields: [key, total_contexts]
    value_format_name: decimal_0
    description: "The total distinct count of context keys."
  }

  measure: total_extended_data_entries {
    label: "Total extended data entries"
    type: count
    filters: [extended_data: "-NULL"]
    drill_fields: [extended_data_detail*]
    value_format_name: decimal_0
    description: "The total number of context entries that contain extended data."
  }

  measure: total_objects_with_extended_data {
    label: "Total objects with extended data"
    type: count_distinct
    sql: ${object_contexts_catalog.primary_key} ;;
    filters: [extended_data: "-NULL"]
    drill_fields: [extended_data_detail*]
    value_format_name: decimal_0
    description: "The total count of unique objects that contain at least one context with extended data."
  }


  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Drill Helper Measures ----------------------
  # --------------------------------------------------------------------------------------------------------

  measure: drill_contexts_by_key {
    hidden: yes
    type: number
    sql: ${total_contexts} ;;
    drill_fields: [key, total_contexts]
    description: "Drill helper for Top-N context tag keys by occurrence count."
  }

  measure: drill_contexts_over_time {
    hidden: yes
    type: number
    sql: ${total_contexts} ;;
    drill_fields: [context_creation_date, total_contexts]
    description: "Drill helper for daily context creation trend."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Sets (Drill Fields) ------------------------
  # --------------------------------------------------------------------------------------------------------

  set: context_detail {
    fields: [
      project_attributes.project_id,
      object_contexts_catalog.bucket_name,
      object_contexts_catalog.object_name,
      key,
      value,
      context_creation_time
    ]
  }

  set: extended_data_detail {
    fields: [
      project_attributes.project_id,
      object_contexts_catalog.bucket_name,
      object_contexts_catalog.object_name,
      key,
      value,
      extended_data
    ]
  }

  drill_fields: [context_detail*]
}
