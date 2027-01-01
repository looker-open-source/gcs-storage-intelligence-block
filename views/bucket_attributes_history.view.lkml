# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Feb 12, 2026
# Modified Date: Dec 9, 2026
# Purpose: Contains information about the Bucket Attributes View Table inside the Storage Intelligence linked Dataset.
# --------------------------------------------------------------------------

view: bucket_attributes_history {
  derived_table: {
    sql:
      SELECT
        snapshotTime,
        name,
        timeCreated,
        location,
        project,
        storageClass,
        objectCount,
        totalSize,
        metageneration
      FROM
        `@{PROJECT_ID}.@{BIGQUERY_DATASET}.bucket_attributes_view`
      GROUP BY
        1,2,3,4,5,6,7,8,9;;
  }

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
        COALESCE(CAST(${TABLE}.snapshotTime AS STRING), ''), '_',
        COALESCE(CAST(${TABLE}.timeCreated AS STRING), ''), '_',
        COALESCE(${TABLE}.name, ''), '_',
        COALESCE(${TABLE}.location, ''), '_',
        COALESCE(CAST(${TABLE}.metageneration AS STRING), ''), '_',
        COALESCE(CAST(${TABLE}.project AS STRING), '')
      );;
    description: "Unique composite identifier for a specific bucket state at a point in time. Formed by concatenating snapshot time, creation time, bucket name, location, metageneration, and project."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: bucket_name {
    label: "Bucket name"
    type: string
    sql: ${TABLE}.name ;;
    link: {
      label: "Open Bucket in Google Cloud Console"
      url: "https://console.cloud.google.com/storage/browser/{{ value | encode_uri }}{% if project_attributes.project_id._is_selected and project_attributes.project_id._value != blank %}?project={{ project_attributes.project_id._value | url_encode }}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    link: {
      label: "[Object Level — Latest Snapshot] Object Storage Classes in This Bucket"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_attributes.total_storage_size\":\"#1A73E8\",\"object_attributes.object_count\":\"#7CB342\"},\"y_axes\":[{\"label\":\"Total Storage Size\",\"orientation\":\"left\",\"series\":[{\"id\":\"object_attributes.total_storage_size\",\"name\":\"Total storage size\",\"axisId\":\"object_attributes.total_storage_size\"}],\"showLabels\":true,\"showValues\":true},{\"label\":\"Total Objects\",\"orientation\":\"right\",\"series\":[{\"id\":\"object_attributes.object_count\",\"name\":\"Total objects\",\"axisId\":\"object_attributes.object_count\"}],\"showLabels\":true,\"showValues\":true}],\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_attributes?fields=object_attributes.storage_class,object_attributes.object_count,object_attributes.total_storage_size&f[object_attributes.bucket_name]={{ value | url_encode }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_attributes.total_storage_size+desc&limit=25"
    }
    link: {
      label: "[Object Level — Latest Snapshot] Object Encryptions in This Bucket"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_attributes.total_storage_size\":\"#1A73E8\",\"object_attributes.object_count\":\"#7CB342\"},\"y_axes\":[{\"label\":\"Total Storage Size\",\"orientation\":\"left\",\"series\":[{\"id\":\"object_attributes.total_storage_size\",\"name\":\"Total storage size\",\"axisId\":\"object_attributes.total_storage_size\"}],\"showLabels\":true,\"showValues\":true},{\"label\":\"Total Objects\",\"orientation\":\"right\",\"series\":[{\"id\":\"object_attributes.object_count\",\"name\":\"Total objects\",\"axisId\":\"object_attributes.object_count\"}],\"showLabels\":true,\"showValues\":true}],\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_attributes?fields=object_attributes.object_encryption_type_formatted,object_attributes.object_count,object_attributes.total_storage_size&f[object_attributes.bucket_name]={{ value | url_encode }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_attributes.total_storage_size+desc&limit=25"
    }
    link: {
      label: "[Object Level — Latest Snapshot] Top 100 Largest Objects in This Bucket"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_attributes?fields=object_attributes.bucket_name,object_attributes.storage_class,object_attributes.object_encryption_type_formatted,object_attributes.object_name,object_attributes.size,object_attributes.created_date&f[object_attributes.bucket_name]={{ value | url_encode }}&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Object Mutations: Latest 15 Created, Updated & Deleted Events"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_http_method,object_events.request_operation,object_events.size,object_events.response_status&f[object_events.bucket_name]={{ value | url_encode }}&f[object_events.request_http_method]=PUT,POST,PATCH,DELETE{% if _filters['bucket_attributes_history.snapshot_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['bucket_attributes_history.snapshot_date'] | url_encode }}{% endif %}&sorts=object_events.request_completion_time+desc&limit=15&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Daily Object Mutations: Latest 15 Active Dates — PUT / POST / PATCH / DELETE (Stacked Column)"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"stacking\":\"normal\",\"show_totals_labels\":true,\"x_axis_scale\":\"ordinal\",\"x_axis_reversed\":true,\"series_colors\":{\"PUT - object_events.total_requests\":\"#1A73E8\",\"POST - object_events.total_requests\":\"#2BB8CA\",\"PATCH - object_events.total_requests\":\"#F9AB00\",\"DELETE - object_events.total_requests\":\"#EA4335\"},\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_date,object_events.request_http_method,object_events.total_requests&pivots=object_events.request_http_method&column_limit=6&f[object_events.bucket_name]={{ value | url_encode }}&f[object_events.request_http_method]=PUT,POST,PATCH,DELETE{% if _filters['bucket_attributes_history.snapshot_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['bucket_attributes_history.snapshot_date'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+desc&limit=15"
    }
    link: {
      label: "Explore Bucket Configuration & Security"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_attributes?fields=bucket_attributes.bucket_name,bucket_attributes.location,bucket_attributes.storage_class,bucket_attributes.public_access_prevention,bucket_attributes.uniform_bucket_level_access_status,bucket_attributes.bucket_default_encryption,bucket_attributes.total_storage_size&f[bucket_attributes.bucket_name]={{ value | url_encode }}&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Explore Bucket Activity & 429 Errors"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_activity?fields=bucket_activity.snapshot_start_date,bucket_activity.bucket_name,bucket_activity.total_requests,bucket_activity.total_429_error_responses,bucket_activity.error_rate,bucket_activity.total_data_egress&f[bucket_activity.bucket_name]={{ value | url_encode }}&sorts=bucket_activity.snapshot_start_date+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The name of the Google Cloud Storage (GCS) bucket from which data is being sourced."
  }

  dimension: bucket_total_size {
    label: "Bucket total storage size"
    type: number
    hidden: no
    sql:
      {% if size_unit._parameter_value == "PiB" %}
        ${TABLE}.totalSize / (1125899906842624)
      {% elsif size_unit._parameter_value == "TiB" %}
        ${TABLE}.totalSize / (1099511627776)
      {% elsif size_unit._parameter_value == "GiB" %}
        ${TABLE}.totalSize / (1073741824)
      {% elsif size_unit._parameter_value == "MiB" %}
        ${TABLE}.totalSize / (1048576)
      {% elsif size_unit._parameter_value == "KiB" %}
        ${TABLE}.totalSize / (1024)
      {% else %}
        ${TABLE}.totalSize
      {% endif %};;
    html:
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = size_unit._parameter_value %}
        {% if u == "PiB" %}
          {% assign b = value | times: 1125899906842624.0 %}
        {% elsif u == "TiB" %}
          {% assign b = value | times: 1099511627776.0 %}
        {% elsif u == "GiB" %}
          {% assign b = value | times: 1073741824.0 %}
        {% elsif u == "MiB" %}
          {% assign b = value | times: 1048576.0 %}
        {% elsif u == "KiB" %}
          {% assign b = value | times: 1024.0 %}
        {% else %}
          {% assign b = value | times: 1.0 %}
        {% endif %}
        {% assign abs_b = b | abs %}
        {% if abs_b >= 1152921504606846976.0 %}
          <span>{{ b | divided_by: 1152921504606846976.0 | round: 2 }} EiB</span>
        {% elsif abs_b >= 1125899906842624.0 %}
          <span>{{ b | divided_by: 1125899906842624.0 | round: 2 }} PiB</span>
        {% elsif abs_b >= 1099511627776.0 %}
          <span>{{ b | divided_by: 1099511627776.0 | round: 2 }} TiB</span>
        {% elsif abs_b >= 1073741824.0 %}
          <span>{{ b | divided_by: 1073741824.0 | round: 2 }} GiB</span>
        {% elsif abs_b >= 1048576.0 %}
          <span>{{ b | divided_by: 1048576.0 | round: 2 }} MiB</span>
        {% elsif abs_b >= 1024.0 %}
          <span>{{ b | divided_by: 1024.0 | round: 2 }} KiB</span>
        {% else %}
          <span>{{ b | round: 0 }} B</span>
        {% endif %}
      {% endif %}
    ;;
    description: "The calculated total storage size of the bucket. The value is dynamically converted to the unit selected in the 'Size Unit' parameter (KiB, MiB, GiB, TiB, PiB)."
  }

  dimension: location {
    label: "Location"
    type: string
    sql: ${TABLE}.location ;;
    drill_fields: [project_attributes.project_id, bucket_name]
    description: "The geographic location where the bucket's data resides. Values can represent a single region (e.g., 'us-central1'), dual-region, or multi-region (e.g., 'US'). Determines data residency, availability, and pricing."
  }

  dimension: metageneration {
    label: "Metageneration"
    hidden: yes
    type: number
    sql: ${TABLE}.metageneration ;;
    description: "The version counter for the bucket's metadata. This number increments whenever bucket configuration properties are updated."
  }

  dimension: object_count {
    label: "Object count"
    type: number
    hidden: yes
    sql: ${TABLE}.objectCount ;;
    description: "The total number of objects (files) stored in the bucket at the time of the snapshot."
  }

  dimension: project {
    label: "Project number"
    type: string
    sql: CAST(${TABLE}.project AS STRING) ;;
    drill_fields: [bucket_name, storage_class]
    description: "The unique, immutable numeric identifier for the Google Cloud project containing this bucket."
  }

  dimension: storage_class {
    label: "Storage class"
    type: string
    sql: ${TABLE}.storageClass ;;
    drill_fields: [bucket_name, location]
    description: "The default storage tier assigned to new objects in the bucket. Determines the balance between storage costs and retrieval pricing. Common values include 'Standard', 'Nearline', 'Coldline', 'Archive', and 'Rapid' ."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Aid Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimension Group -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension_group: snapshot {
    group_label: "Snapshot time"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.snapshotTime ;;
    description: "The snapshotTime field in the GCS Storage Intelligence table is a timestamp string in RFC 3339 format. It represents the point-in-time when the bucket snapshot was captured, effectively grouping bucket snapshots. For the precise time rows were inserted into the table, refer to the Events Explore."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: object_sum {
    label: "Total objects"
    type: number
    value_format: "#,##0"
    sql: ${object_sum_base} ;;
    link: {
      label: "[Object Level — Latest Snapshot] Top 100 Largest Objects (Object Attributes)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_attributes?fields=object_attributes.bucket_name,object_attributes.object_name,object_attributes.storage_class,object_attributes.object_encryption_type_formatted,object_attributes.size,object_attributes.created_date&sorts=object_attributes.size+desc&limit=100{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_attributes.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.bucket_name'] != blank %}&f[object_attributes.bucket_name]={{ _filters['bucket_attributes_history.bucket_name'] | url_encode }}{% endif %}{% if location._is_selected %}{% if location._value != blank %}&f[object_attributes.location]={{ location._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.location'] != blank %}&f[object_attributes.location]={{ _filters['bucket_attributes_history.location'] | url_encode }}{% endif %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% unless bucket_name._in_query %}{% if storage_class._is_selected %}{% if storage_class._value != blank %}&f[object_attributes.storage_class]={{ storage_class._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.storage_class'] != blank %}&f[object_attributes.storage_class]={{ _filters['bucket_attributes_history.storage_class'] | url_encode }}{% endif %}{% endunless %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Object Mutations: Latest 15 Created, Updated & Deleted Events"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_http_method,object_events.request_operation,object_events.size,object_events.response_status&f[object_events.request_http_method]=PUT,POST,PATCH,DELETE&sorts=object_events.request_completion_time+desc&limit=15{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['bucket_attributes_history.bucket_name'] | url_encode }}{% endif %}{% if location._is_selected %}{% if location._value != blank %}&f[object_events.location]={{ location._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.location'] != blank %}&f[object_events.location]={{ _filters['bucket_attributes_history.location'] | url_encode }}{% endif %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% if snapshot_date._is_selected %}{% if snapshot_date._value != blank %}&f[object_events.request_completion_date]={{ snapshot_date._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.snapshot_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['bucket_attributes_history.snapshot_date'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Daily Object Mutations: Latest 15 Active Dates — PUT / POST / PATCH / DELETE (Stacked Column)"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"stacking\":\"normal\",\"show_totals_labels\":true,\"x_axis_scale\":\"ordinal\",\"x_axis_reversed\":true,\"series_colors\":{\"PUT - object_events.total_requests\":\"#1A73E8\",\"POST - object_events.total_requests\":\"#2BB8CA\",\"PATCH - object_events.total_requests\":\"#F9AB00\",\"DELETE - object_events.total_requests\":\"#EA4335\"},\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_date,object_events.request_http_method,object_events.total_requests&pivots=object_events.request_http_method&column_limit=6&f[object_events.request_http_method]=PUT,POST,PATCH,DELETE&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+desc&limit=15{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['bucket_attributes_history.bucket_name'] | url_encode }}{% endif %}{% if location._is_selected %}{% if location._value != blank %}&f[object_events.location]={{ location._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.location'] != blank %}&f[object_events.location]={{ _filters['bucket_attributes_history.location'] | url_encode }}{% endif %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% if _filters['bucket_attributes_history.snapshot_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['bucket_attributes_history.snapshot_date'] | url_encode }}{% endif %}"
    }
    link: {
      label: "Object Count Growth Over Time (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_attributes_history.object_sum\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_objects_over_time._link | replace: '&limit=500', '' }}{% if snapshot_date._in_query %}&f[bucket_attributes_history.snapshot_date]={{ _filters['bucket_attributes_history.snapshot_date'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_attributes_history.snapshot_date+asc&limit=90"
    }
    link: {
      label: "Top 10 Highest-Object Buckets Daily Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"defaults_version\":1}' %}{{ drill_history_objects_by_bucket._link | replace: '&limit=500', '' }}{% if snapshot_date._in_query %}&f[bucket_attributes_history.snapshot_date]={{ _filters['bucket_attributes_history.snapshot_date'] | url_encode }}{% endif %}&f[bucket_history_top_rank_aux.object_count_rank]=%3C%3D10&pivots=bucket_attributes_history.bucket_name&column_limit=10&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_attributes_history.snapshot_date+asc&limit=90"
    }
    description: "A measure that sums the total number of objects inside buckets per historical snapshot date."
  }

  measure: total_storage_size {
    label: "Total storage size"
    type: number
    value_format_name: dynamic_thousands_2
    sql: ${total_storage_size_base} ;;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = size_unit._parameter_value %}
        {% if u == "PiB" %}
          {% assign b = value | times: 1125899906842624.0 %}
        {% elsif u == "TiB" %}
          {% assign b = value | times: 1099511627776.0 %}
        {% elsif u == "GiB" %}
          {% assign b = value | times: 1073741824.0 %}
        {% elsif u == "MiB" %}
          {% assign b = value | times: 1048576.0 %}
        {% elsif u == "KiB" %}
          {% assign b = value | times: 1024.0 %}
        {% else %}
          {% assign b = value | times: 1.0 %}
        {% endif %}
        {% assign abs_b = b | abs %}
        {% if abs_b >= 1152921504606846976.0 %}
          <span>{{ b | divided_by: 1152921504606846976.0 | round: 2 }} EiB</span>
        {% elsif abs_b >= 1125899906842624.0 %}
          <span>{{ b | divided_by: 1125899906842624.0 | round: 2 }} PiB</span>
        {% elsif abs_b >= 1099511627776.0 %}
          <span>{{ b | divided_by: 1099511627776.0 | round: 2 }} TiB</span>
        {% elsif abs_b >= 1073741824.0 %}
          <span>{{ b | divided_by: 1073741824.0 | round: 2 }} GiB</span>
        {% elsif abs_b >= 1048576.0 %}
          <span>{{ b | divided_by: 1048576.0 | round: 2 }} MiB</span>
        {% elsif abs_b >= 1024.0 %}
          <span>{{ b | divided_by: 1024.0 | round: 2 }} KiB</span>
        {% else %}
          <span>{{ b | round: 0 }} B</span>
        {% endif %}
      {% endif %}
    
      </a>
    ;;
    link: {
      label: "[Object Level — Latest Snapshot] Top 100 Largest Objects (Object Attributes)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_attributes?fields=object_attributes.bucket_name,object_attributes.object_name,object_attributes.storage_class,object_attributes.object_encryption_type_formatted,object_attributes.size,object_attributes.created_date&sorts=object_attributes.size+desc&limit=100{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_attributes.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.bucket_name'] != blank %}&f[object_attributes.bucket_name]={{ _filters['bucket_attributes_history.bucket_name'] | url_encode }}{% endif %}{% if location._is_selected %}{% if location._value != blank %}&f[object_attributes.location]={{ location._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.location'] != blank %}&f[object_attributes.location]={{ _filters['bucket_attributes_history.location'] | url_encode }}{% endif %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% unless bucket_name._in_query %}{% if storage_class._is_selected %}{% if storage_class._value != blank %}&f[object_attributes.storage_class]={{ storage_class._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.storage_class'] != blank %}&f[object_attributes.storage_class]={{ _filters['bucket_attributes_history.storage_class'] | url_encode }}{% endif %}{% endunless %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Object Mutations: Latest 15 Created, Updated & Deleted Events"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_http_method,object_events.request_operation,object_events.size,object_events.response_status&f[object_events.request_http_method]=PUT,POST,PATCH,DELETE&sorts=object_events.request_completion_time+desc&limit=15{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['bucket_attributes_history.bucket_name'] | url_encode }}{% endif %}{% if location._is_selected %}{% if location._value != blank %}&f[object_events.location]={{ location._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.location'] != blank %}&f[object_events.location]={{ _filters['bucket_attributes_history.location'] | url_encode }}{% endif %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% if snapshot_date._is_selected %}{% if snapshot_date._value != blank %}&f[object_events.request_completion_date]={{ snapshot_date._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.snapshot_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['bucket_attributes_history.snapshot_date'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Daily Object Mutations: Latest 15 Active Dates — PUT / POST / PATCH / DELETE (Stacked Column)"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"stacking\":\"normal\",\"show_totals_labels\":true,\"x_axis_scale\":\"ordinal\",\"x_axis_reversed\":true,\"series_colors\":{\"PUT - object_events.total_requests\":\"#1A73E8\",\"POST - object_events.total_requests\":\"#2BB8CA\",\"PATCH - object_events.total_requests\":\"#F9AB00\",\"DELETE - object_events.total_requests\":\"#EA4335\"},\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_date,object_events.request_http_method,object_events.total_requests&pivots=object_events.request_http_method&column_limit=6&f[object_events.request_http_method]=PUT,POST,PATCH,DELETE&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+desc&limit=15{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['bucket_attributes_history.bucket_name'] | url_encode }}{% endif %}{% if location._is_selected %}{% if location._value != blank %}&f[object_events.location]={{ location._value | url_encode }}{% endif %}{% elsif _filters['bucket_attributes_history.location'] != blank %}&f[object_events.location]={{ _filters['bucket_attributes_history.location'] | url_encode }}{% endif %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% if _filters['bucket_attributes_history.snapshot_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['bucket_attributes_history.snapshot_date'] | url_encode }}{% endif %}"
    }
    link: {
      label: "Storage Growth by Storage Class (Stacked Area Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_area\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"stacking\":\"normal\",\"y_axes\":[{\"label\":\"Total Storage Size (' | append: size_unit._parameter_value | append: ')\",\"orientation\":\"left\",\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_history_by_class_over_time._link | replace: '&limit=500', '' }}{% if snapshot_date._in_query %}&f[bucket_attributes_history.snapshot_date]={{ _filters['bucket_attributes_history.snapshot_date'] | url_encode }}{% endif %}&pivots=bucket_attributes_history.storage_class&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_attributes_history.snapshot_date+asc&limit=90"
    }
    link: {
      label: "Total Storage Growth Over Time (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_attributes_history.total_storage_size\":\"#1A73E8\"},\"y_axes\":[{\"label\":\"Total Storage Size (' | append: size_unit._parameter_value | append: ')\",\"orientation\":\"left\",\"series\":[{\"axisId\":\"bucket_attributes_history.total_storage_size\",\"id\":\"bucket_attributes_history.total_storage_size\",\"name\":\"Total storage size\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_history_over_time._link | replace: '&limit=500', '' }}{% if snapshot_date._in_query %}&f[bucket_attributes_history.snapshot_date]={{ _filters['bucket_attributes_history.snapshot_date'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_attributes_history.snapshot_date+asc&limit=90"
    }
    link: {
      label: "Top 10 Largest Buckets Daily Storage Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"y_axes\":[{\"label\":\"Total Storage Size (' | append: size_unit._parameter_value | append: ')\",\"orientation\":\"left\",\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_history_by_bucket._link | replace: '&limit=500', '' }}{% if snapshot_date._in_query %}&f[bucket_attributes_history.snapshot_date]={{ _filters['bucket_attributes_history.snapshot_date'] | url_encode }}{% endif %}&f[bucket_history_top_rank_aux.storage_rank]=%3C%3D10&pivots=bucket_attributes_history.bucket_name&column_limit=10&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_attributes_history.snapshot_date+asc&limit=90"
    }
    description: "Calculates the total storage size. Visualizations display a formatted string (e.g., '5.2 GiB') via HTML. For exports (CSV/Excel), this returns the raw numeric value scaled to the unit selected in the 'Size Unit' parameter."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Aid Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: object_sum_base {
    label: "Total objects (base)"
    hidden: yes
    type: sum
    sql: ${object_count} ;;
    description: "Hidden symmetric-aggregate-safe sum helper behind object_sum so Looker suppresses recursive default Show All while keeping explicit drill links."
  }

  measure: total_storage_size_base {
    label: "Total storage size (base)"
    hidden: yes
    type: sum
    sql:
      {% if size_unit._parameter_value == "PiB" %}
        ${TABLE}.totalSize / POW(1024,5)
      {% elsif size_unit._parameter_value == "TiB" %}
        ${TABLE}.totalSize / POW(1024,4)
      {% elsif size_unit._parameter_value == "GiB" %}
        ${TABLE}.totalSize / POW(1024,3)
      {% elsif size_unit._parameter_value == "MiB" %}
        ${TABLE}.totalSize / POW(1024,2)
      {% elsif size_unit._parameter_value == "KiB" %}
        ${TABLE}.totalSize / (1024)
      {% else %}
        ${TABLE}.totalSize
      {% endif %};;
    description: "Hidden symmetric-aggregate-safe sum helper behind total_storage_size so Looker suppresses recursive default Show All while keeping explicit drill links."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Parameters -------------------------------
  # --------------------------------------------------------------------------------------------------------

  parameter: size_unit {
    type: unquoted
    label: "Storage size unit"

    allowed_value: {
      label: "PiB"
      value: "PiB"
    }

    allowed_value: {
      label: "TiB"
      value: "TiB"
    }

    allowed_value: {
      label: "GiB"
      value: "GiB"
    }

    allowed_value: {
      label: "MiB"
      value: "MiB"
    }

    allowed_value: {
      label: "KiB"
      value: "KiB"
    }

    allowed_value: {
      label: "B"
      value: "B"
    }

    default_value: "GiB"
    description: "This parameter allows users to select the desired byte unit for storage size visualizations and file downloads (CSV, Sheets). The default value is GiB."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Drill Helper Measures ----------------------
  # --------------------------------------------------------------------------------------------------------

  measure: drill_history_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [snapshot_date, bucket_name, total_storage_size]
    description: "Pivoted drill helper paired with bucket_history_top_rank_aux.storage_rank <= 10 for definitive Top-10 largest buckets daily storage trend."
  }

  measure: drill_history_by_class_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [snapshot_date, storage_class, total_storage_size]
    description: "Pivoted drill helper for historical storage growth stacked by storage class."
  }

  measure: drill_history_objects_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [snapshot_date, bucket_name, object_sum]
    description: "Pivoted drill helper paired with bucket_history_top_rank_aux.object_count_rank <= 10 for definitive Top-10 highest-object buckets daily trend."
  }

  measure: drill_history_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [snapshot_date, total_storage_size]
    description: "Drill helper for historical storage size growth trend (1 dim + 1 measure)."
  }

  measure: drill_objects_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [snapshot_date, object_sum]
    description: "Drill helper for historical object count growth trend (1 dim + 1 measure)."
  }
}
