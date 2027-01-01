# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Oct 5, 2026
# Modified Date: Dec 9, 2026
# Purpose: Contains information about the Object Context Catalog View Table inside the Storage Intelligence linked Dataset.
# --------------------------------------------------------------------------

view: object_contexts_catalog {

  sql_table_name: `@{PROJECT_ID}.@{BIGQUERY_DATASET}.object_contexts_catalog_view` ;;

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Primary Key -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: primary_key {
    label: "Primary key"
    hidden: yes
    primary_key: yes
    type: string
    sql:
      CONCAT(
        COALESCE(CAST(${TABLE}.project AS STRING), ''), '_',
        COALESCE(${TABLE}.bucket, ''), '_',
        COALESCE(${TABLE}.name, ''), '_',
        COALESCE(CAST(${TABLE}.generation AS STRING), '')
      ) ;;
    description: "A hidden, composite primary key uniquely identifying each record using project, bucket, object name, and generation."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: bucket_name {
    label: "Bucket name"
    type: string
    sql: ${TABLE}.bucket ;;
    drill_fields: [object_contexts_catalog__contexts.key]
    link: {
      label: "Open Bucket in Google Cloud Console"
      url: "https://console.cloud.google.com/storage/browser/{{ value | encode_uri }}{% if project_attributes.project_id._is_selected and project_attributes.project_id._value != blank %}?project={{ project_attributes.project_id._value | url_encode }}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    link: {
      label: "[Object Level] Top 100 Context-Tagged Objects in This Bucket"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_contexts_catalog?fields=project_attributes.project_id,object_contexts_catalog.bucket_name,object_contexts_catalog.object_name,object_contexts_catalog.context_keys_summary,object_contexts_catalog.context_pairs_preview,object_contexts_catalog.has_extended_data,object_contexts_catalog.total_contexts&f[object_contexts_catalog.bucket_name]={{ value | url_encode }}&sorts=object_contexts_catalog.total_contexts+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "[Enriched Aux] Tagged Objects with Size, Storage Class & Public Access (Top 100)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_contexts_catalog?fields=project_attributes.project_id,object_contexts_catalog.bucket_name,object_contexts_catalog.object_name,object_contexts_catalog.context_keys_summary,object_context_attributes_aux.storage_class,object_context_attributes_aux.read_public_access,object_context_attributes_aux.object_size_bytes&f[object_contexts_catalog.bucket_name]={{ value | url_encode }}&sorts=object_context_attributes_aux.object_size_bytes+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Top 15 Depth-1 Prefixes with Contexts (Ranked Table)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_cell_visualizations\":{\"object_contexts_catalog.object_count\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E0F7FA\",\"#2BB8CA\"]}},\"object_contexts_catalog.total_contexts\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#FCE4EC\",\"#E574B1\"]}}},\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_contexts_catalog?fields=object_contexts_catalog.prefix,object_contexts_catalog.object_count,object_contexts_catalog.total_contexts,object_contexts_catalog.total_objects_with_extended_data&f[object_contexts_catalog.bucket_name]={{ value | url_encode }}&f[object_contexts_catalog.prefix_depth]=1&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_contexts_catalog.object_count+desc&limit=15"
    }
    link: {
      label: "Explore Bucket Configuration & Security"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_attributes?fields=bucket_attributes.bucket_name,bucket_attributes.location,bucket_attributes.storage_class,bucket_attributes.public_access_prevention,bucket_attributes.uniform_bucket_level_access_status,bucket_attributes.bucket_default_encryption,bucket_attributes.total_storage_size&f[bucket_attributes.bucket_name]={{ value | url_encode }}&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Explore Bucket Activity & 429 Errors"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_activity?fields=bucket_activity.snapshot_start_date,bucket_activity.bucket_name,bucket_activity.total_requests,bucket_activity.total_429_error_responses,bucket_activity.error_rate,bucket_activity.total_data_egress&f[bucket_activity.bucket_name]={{ value | url_encode }}&sorts=bucket_activity.snapshot_start_date+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The unique name of the Google Cloud Storage (GCS) bucket where the object resides."
  }

  dimension: context_count_per_object {
    label: "Context count per object"
    type: number
    sql: ARRAY_LENGTH(${TABLE}.contexts) ;;
    description: "The exact number of context entries attached to this individual object version."
  }

  dimension: context_keys_summary {
    label: "Context keys"
    type: string
    sql: ARRAY_TO_STRING(ARRAY(SELECT DISTINCT ctx.key FROM UNNEST(${TABLE}.contexts) AS ctx WHERE ctx.key IS NOT NULL ORDER BY ctx.key), ', ') ;;
    description: "Sorted comma-separated list of distinct context keys attached to this object version so object-level drills surface context tags immediately without joining."
  }

  dimension: context_pairs_preview {
    label: "Context pairs preview"
    type: string
    sql: ARRAY_TO_STRING(ARRAY(SELECT CONCAT(ctx.key, '=', COALESCE(ctx.value, '')) FROM UNNEST(${TABLE}.contexts) AS ctx WHERE ctx.key IS NOT NULL ORDER BY ctx.key LIMIT 5), ' | ') ;;
    description: "Inline preview of up to 5 key=value context pairs attached to this object version."
  }

  dimension: contexts {
    hidden: yes
    sql: ${TABLE}.contexts ;;
    description: "Raw repeated record of object contexts for unnesting."
  }

  dimension: generation {
    label: "Generation"
    type: string
    sql: CAST(${TABLE}.generation AS STRING) ;;
    description: "A unique identifier for each object's version, present regardless of the bucket's versioning configuration."
  }

  dimension: has_extended_data {
    label: "Has extended data?"
    type: yesno
    sql: EXISTS(SELECT 1 FROM UNNEST(${TABLE}.contexts) AS ctx WHERE ctx.extendedData IS NOT NULL) ;;
    description: "Indicates whether this context-tagged object has at least one context entry containing structured JSON extendedData."
  }

  dimension: location {
    label: "Location"
    type: string
    sql: ${TABLE}.location ;;
    drill_fields: [project_attributes.project_id, bucket_name]
    description: "The region or multi-region location of the source Google Cloud Storage (GCS) object."
  }

  dimension: object_age {
    label: "Object age (days)"
    type: number
    sql: DATE_DIFF(CURRENT_DATE(), DATE(${TABLE}.timeCreated), DAY) ;;
    description: "The date difference between the current date and the object's created date in days."
  }

  dimension: object_name {
    label: "Object name"
    type: string
    sql: ${TABLE}.name ;;
    link: {
      label: "Open Object in Google Cloud Console"
      url: "{% assign _proj_q = '' %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}{% assign _proj_q = project_attributes.project_id._value | url_encode | prepend: '?project=' %}{% endif %}{% endif %}{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}https://console.cloud.google.com/storage/browser/_details/{{ bucket_name._value | encode_uri }}/{{ value | encode_uri }}{{ _proj_q }}{% endif %}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    link: {
      label: "Inspect Object Metadata, Size & Encryption (Object Attributes)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_attributes?fields=object_attributes.bucket_name,object_attributes.object_name,object_attributes.storage_class,object_attributes.object_encryption_type_formatted,object_attributes.size,object_attributes.object_status,object_attributes.read_public_access&f[object_attributes.object_name]={{ value | url_encode }}&limit=100{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_attributes.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['object_contexts_catalog.bucket_name'] != blank %}&f[object_attributes.bucket_name]={{ _filters['object_contexts_catalog.bucket_name'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The name of the Google Cloud Storage (GCS) object from which data is being sourced."
  }

  dimension: project {
    label: "Project number"
    type: string
    sql: CAST(${TABLE}.project AS STRING) ;;
    drill_fields: [bucket_name, location]
    description: "The Google Cloud project number associated with the project that contains the bucket."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Extra Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: file_extension {
    label: "File extension"
    type: string
    sql: UPPER(REGEXP_EXTRACT(${TABLE}.name, r'([^.]+)$')) ;;
    description: "This field provides the object's file extension, which is the suffix of the file name appearing after the final period."
  }

  dimension: folder {
    label: "Folder"
    type: string
    sql: COALESCE(REGEXP_EXTRACT(${TABLE}.name,r'^([^\/]*\/).*'), '-') ;;
    drill_fields: [object_name]
    link: {
      label: "Open Prefix in Google Cloud Console"
      url: "{% assign _proj_q = '' %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}{% assign _proj_q = project_attributes.project_id._value | url_encode | prepend: '?project=' %}{% endif %}{% endif %}{% if bucket_name._is_selected %}{% if bucket_name._value != blank and value != '-' and value != blank %}https://console.cloud.google.com/storage/browser/{{ bucket_name._value | encode_uri }}/{{ value | encode_uri | replace: '%2F', '/' }}{{ _proj_q }}{% endif %}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    description: "Indicates if the object resides within a directory structure. The folder represents the object's immediate parent directory."
  }

  dimension: inside_a_folder {
    label: "Is object inside a folder"
    type: yesno
    sql:  IF(${folder} = '-', FALSE, TRUE);;
    description: "A boolean flag denoting the object's presence within a directory hierarchy."
  }

  dimension: prefix {
    label: "Object prefix"
    type: string
    sql:
      COALESCE(
        {% if prefix_depth._parameter_value == "1" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){1})')
        {% elsif prefix_depth._parameter_value == "2" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){2})')
        {% elsif prefix_depth._parameter_value == "3" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){3})')
        {% elsif prefix_depth._parameter_value == "4" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){4})')
        {% elsif prefix_depth._parameter_value == "5" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){5})')
        {% elsif prefix_depth._parameter_value == "6" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){6})')
        {% elsif prefix_depth._parameter_value == "7" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){7})')
        {% elsif prefix_depth._parameter_value == "8" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){8})')
        {% elsif prefix_depth._parameter_value == "9" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){9})')
        {% elsif prefix_depth._parameter_value == "10" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){10})')
        {% elsif prefix_depth._parameter_value == "11" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){11})')
        {% elsif prefix_depth._parameter_value == "12" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){12})')
        {% elsif prefix_depth._parameter_value == "13" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){13})')
        {% elsif prefix_depth._parameter_value == "14" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){14})')
        {% elsif prefix_depth._parameter_value == "15" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){15})')
        {% else %}
          REGEXP_EXTRACT(${TABLE}.name, r'^(.*\/)[^\/]+$')
        {% endif %}
      , "(root / no prefix)");;
    drill_fields: [object_name]
    link: {
      label: "Open Prefix in Google Cloud Console"
      url: "{% assign _proj_q = '' %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}{% assign _proj_q = project_attributes.project_id._value | url_encode | prepend: '?project=' %}{% endif %}{% endif %}{% if bucket_name._is_selected %}{% if bucket_name._value != blank and value != '(root / no prefix)' and value != blank %}https://console.cloud.google.com/storage/browser/{{ bucket_name._value | encode_uri }}/{{ value | encode_uri | replace: '%2F', '/' }}{{ _proj_q }}{% endif %}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    description: "The Object Prefix dimension displays folder paths up to a specified depth, allowing users to analyze data at desired folder levels. For example, selecting a Prefix Depth of '2' shows paths like '/sub-folder1/sub-folder2/'."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimension Group -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension_group: catalog_updated {
    group_label: "Catalog updated time"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.catalogUpdatedTime ;;
    description: "The timestamp when the catalog was updated."
  }

  dimension_group: created {
    group_label: "Time created"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.timeCreated ;;
    description: "A timestamp representing the object's creation time."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: bucket_count {
    value_format_name: decimal_0
    label: "Total buckets"
    type: count_distinct
    sql: ${bucket_name} ;;
    drill_fields: [project_attributes.project_id, bucket_name, location, object_count, total_contexts, total_objects_with_extended_data]
    link: {
      label: "[Bucket Level] Top 15 Buckets by Tagged Objects (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_contexts_catalog.object_count\":\"#2BB8CA\"},\"defaults_version\":1}' %}{{ drill_tagged_objects_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_contexts_catalog.object_count+desc&limit=15"
    }
    link: {
      label: "[Object Level] Top 100 Context-Tagged Objects (Keys & Values)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_tagged_objects_context_detail._link | replace: '&limit=500', '' }}&sorts=object_contexts_catalog.total_contexts+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "This measure calculates the count of unique buckets containing at least one object with context annotations."
  }

  measure: object_count {
    label: "Total objects"
    value_format: "#,##0"
    type: count
    drill_fields: [summary_drill*]
    link: {
      label: "[Object Level] Top 100 Context-Tagged Objects (Keys, Values & Extended Data)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_tagged_objects_context_detail._link | replace: '&limit=500', '' }}&sorts=object_contexts_catalog.total_contexts+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "[Enriched Aux] Tagged Objects with Size, Storage Class & Public Access (Top 100)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_tagged_objects_enriched._link | replace: '&limit=500', '' }}&sorts=object_context_attributes_aux.object_size_bytes+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "[Bucket Level] Top 15 Buckets by Tagged Objects (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_contexts_catalog.object_count\":\"#2BB8CA\"},\"defaults_version\":1}' %}{{ drill_tagged_objects_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_contexts_catalog.object_count+desc&limit=15"
    }
    link: {
      label: "Top 15 Context Keys by Tagged Objects (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_contexts_catalog.object_count\":\"#2BB8CA\"},\"defaults_version\":1}' %}{{ drill_tagged_objects_by_key._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_contexts_catalog.object_count+desc&limit=15"
    }
    description: "A measure that counts the total number of objects that have a context."
  }

  measure: total_contexts {
    value_format_name: decimal_0
    label: "Total contexts"
    type: sum
    sql: ARRAY_LENGTH(${TABLE}.contexts) ;;
    drill_fields: [context_drill_detail*]
    link: {
      label: "[Object Level] Top 100 Context-Tagged Objects (Keys, Values & Extended Data)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_tagged_objects_context_detail._link | replace: '&limit=500', '' }}&sorts=object_contexts_catalog.total_contexts+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Daily Context Creation Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_contexts_catalog__contexts.total_contexts\":\"#AD7FE6\"},\"defaults_version\":1}' %}{{ drill_contexts_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_contexts_catalog__contexts.context_creation_date+asc&limit=90"
    }
    description: "The total number of context entries associated with this object version."
  }

  measure: total_objects_with_extended_data {
    label: "Total objects with extended data"
    type: count_distinct
    sql: ${primary_key} ;;
    filters: [has_extended_data: "yes"]
    drill_fields: [extended_data_drill*]
    link: {
      label: "[Object Level] Top 100 Objects with Extended Data Payloads"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_extended_data_objects._link | replace: '&limit=500', '' }}&f[object_contexts_catalog__contexts.extended_data]=-NULL&sorts=object_contexts_catalog.bucket_name+asc,object_contexts_catalog.object_name+asc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    value_format_name: decimal_0
    description: "The total count of unique objects that contain at least one context with extended data."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Parameters -------------------------------
  # --------------------------------------------------------------------------------------------------------

  parameter: prefix_depth {
    label: "Prefix depth"
    type: unquoted

    allowed_value: {
      label: "1"
      value: "1"
    }

    allowed_value: {
      label: "2"
      value: "2"
    }

    allowed_value: {
      label: "3"
      value: "3"
    }

    allowed_value: {
      label: "4"
      value: "4"
    }

    allowed_value: {
      label: "5"
      value: "5"
    }

    allowed_value: {
      label: "6"
      value: "6"
    }

    allowed_value: {
      label: "7"
      value: "7"
    }

    allowed_value: {
      label: "8"
      value: "8"
    }

    allowed_value: {
      label: "9"
      value: "9"
    }

    allowed_value: {
      label: "10"
      value: "10"
    }

    allowed_value: {
      label: "11"
      value: "11"
    }

    allowed_value: {
      label: "12"
      value: "12"
    }

    allowed_value: {
      label: "13"
      value: "13"
    }

    allowed_value: {
      label: "14"
      value: "14"
    }

    allowed_value: {
      label: "15"
      value: "15"
    }

    allowed_value: {
      label: "Full prefix"
      value: "full_prefix"
    }

    default_value: "full_prefix"
    description: "This parameter allows users to specify the prefix depth for the prefix dimension. The default value, 'Full Prefix', displays the complete prefix for objects within a directory hierarchy."
  }


  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Drill Helper Measures ----------------------
  # --------------------------------------------------------------------------------------------------------

  measure: drill_contexts_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [object_contexts_catalog__contexts.context_creation_date, object_contexts_catalog__contexts.total_contexts]
    description: "Drill helper for daily context creation trend."
  }

  measure: drill_extended_data_objects {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [extended_data_drill*]
    description: "Cost-safe drill helper for context-tagged objects carrying structured extended data payloads."
  }

  measure: drill_tagged_objects_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, object_count]
    description: "Drill helper for Top-N buckets by context-tagged object count."
  }

  measure: drill_tagged_objects_by_key {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [object_contexts_catalog__contexts.key, object_count]
    description: "Drill helper for Top-N context keys by tagged object count."
  }

  measure: drill_tagged_objects_context_detail {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [project_attributes.project_id, bucket_name, object_name, context_keys_summary, context_pairs_preview, has_extended_data, total_contexts]
    description: "Object-level drill helper displaying each context-tagged object alongside its attached keys, pairs preview, and extended data flag."
  }

  measure: drill_tagged_objects_enriched {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [enriched_context_objects_drill*]
    description: "Auxiliary-enriched object-level drill helper pairing strictly context-tagged objects with their storage size, storage class, encryption, and public access."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Sets (Drill Fields) ------------------------
  # --------------------------------------------------------------------------------------------------------

  set: context_drill_detail {
    fields: [
      project_attributes.project_id,
      bucket_name,
      object_name,
      object_contexts_catalog__contexts.key,
      object_contexts_catalog__contexts.value,
      object_contexts_catalog__contexts.context_creation_time
    ]
  }

  set: detail {
    fields: [
      project_attributes.project_id,
      bucket_name,
      object_name,
      context_keys_summary,
      has_extended_data,
      total_contexts
    ]
  }

  set: enriched_context_objects_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      object_name,
      context_keys_summary,
      object_context_attributes_aux.storage_class,
      object_context_attributes_aux.read_public_access,
      object_context_attributes_aux.object_size_bytes
    ]
  }

  set: extended_data_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      object_name,
      object_contexts_catalog__contexts.key,
      object_contexts_catalog__contexts.value,
      object_contexts_catalog__contexts.extended_data
    ]
  }

  set: summary_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      location,
      object_count,
      total_contexts,
      total_objects_with_extended_data
    ]
  }

  drill_fields: [summary_drill*]
}
