# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Feb 12, 2026
# Modified Date: Dec 9, 2026
# Purpose: Contains information about the Object Events View Table inside the Storage Intelligence linked Dataset.
# --------------------------------------------------------------------------

view: object_events {

  sql_table_name: `@{PROJECT_ID}.@{BIGQUERY_DATASET}.object_events_view` ;;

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
        COALESCE(CAST(${TABLE}.requestCompletionTimestamp AS STRING), ''), '_',
        COALESCE(${TABLE}.requestId, ''), '_',
        COALESCE(${TABLE}.bucketName, '')
      );;
    description: "Primary key representing a unique log entry. A concatenation of the completion timestamp, the specific request ID, and the target bucket name."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: bucket_name {
    label: "Bucket name"
    type: string
    sql: ${TABLE}.bucketName ;;
    drill_fields: [request_operation]
    link: {
      label: "Open Bucket in Google Cloud Console"
      url: "https://console.cloud.google.com/storage/browser/{{ value | encode_uri }}{% if project_attributes.project_id._is_selected and project_attributes.project_id._value != blank %}?project={{ project_attributes.project_id._value | url_encode }}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    link: {
      label: "Explore Top Objects in This Bucket (Object Attributes)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_attributes?fields=object_attributes.bucket_name,object_attributes.storage_class,object_attributes.object_encryption_type_formatted,object_attributes.object_name,object_attributes.size,object_attributes.created_date&f[object_attributes.bucket_name]={{ value | url_encode }}&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Explore Bucket Configuration & Security"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_attributes?fields=bucket_attributes.bucket_name,bucket_attributes.location,bucket_attributes.storage_class,bucket_attributes.public_access_prevention,bucket_attributes.uniform_bucket_level_access_status,bucket_attributes.bucket_default_encryption,bucket_attributes.total_storage_size&f[bucket_attributes.bucket_name]={{ value | url_encode }}&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Explore Bucket Activity & 429 Errors"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_activity?fields=bucket_activity.snapshot_start_date,bucket_activity.bucket_name,bucket_activity.total_requests,bucket_activity.total_429_error_responses,bucket_activity.error_rate,bucket_activity.total_data_egress&f[bucket_activity.bucket_name]={{ value | url_encode }}&sorts=bucket_activity.snapshot_start_date+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Top 15 Top-Level Object Prefixes — Depth 1 (Ranked Table)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_cell_visualizations\":{\"object_events.total_requests\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}},\"object_events.total_errors\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#FCE8E6\",\"#EA4335\"]}}},\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.prefix,object_events.total_requests,object_events.total_errors,object_events.average_latency_ms&f[object_events.bucket_name]={{ value | url_encode }}&f[object_events.prefix_depth]=1{% if request_completion_date._is_selected %}{% if request_completion_date._value != blank %}&f[object_events.request_completion_date]={{ request_completion_date._value | url_encode }}{% endif %}{% elsif _filters['object_events.request_completion_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['object_events.request_completion_date'] | url_encode }}{% elsif _filters['object_events.request_completion_time'] != blank %}&f[object_events.request_completion_time]={{ _filters['object_events.request_completion_time'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_requests+desc&limit=15"
    }
    link: {
      label: "Top 25 Full-Depth Object Prefixes (Capped Table)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_cell_visualizations\":{\"object_events.total_requests\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}},\"object_events.total_errors\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#FCE8E6\",\"#EA4335\"]}}},\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.prefix,object_events.total_requests,object_events.total_errors,object_events.average_latency_ms&f[object_events.bucket_name]={{ value | url_encode }}{% if request_completion_date._is_selected %}{% if request_completion_date._value != blank %}&f[object_events.request_completion_date]={{ request_completion_date._value | url_encode }}{% endif %}{% elsif _filters['object_events.request_completion_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['object_events.request_completion_date'] | url_encode }}{% elsif _filters['object_events.request_completion_time'] != blank %}&f[object_events.request_completion_time]={{ _filters['object_events.request_completion_time'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_requests+desc&limit=25"
    }
    link: {
      label: "Daily Response Status Trend for Bucket (Time-Series)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"200 - object_events.total_requests\":\"#7CB342\",\"204 - object_events.total_requests\":\"#4CAF50\",\"400 - object_events.total_requests\":\"#F9AB00\",\"401 - object_events.total_requests\":\"#FFB300\",\"403 - object_events.total_requests\":\"#FB8C00\",\"404 - object_events.total_requests\":\"#FDD835\",\"429 - object_events.total_requests\":\"#E8710A\",\"500 - object_events.total_requests\":\"#EA4335\",\"502 - object_events.total_requests\":\"#D93025\",\"503 - object_events.total_requests\":\"#B31412\"},\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_date,object_events.response_status_string,object_events.total_requests&pivots=object_events.response_status_string&column_limit=8&f[object_events.bucket_name]={{ value | url_encode }}{% if request_completion_date._is_selected %}{% if request_completion_date._value != blank %}&f[object_events.request_completion_date]={{ request_completion_date._value | url_encode }}{% endif %}{% elsif _filters['object_events.request_completion_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['object_events.request_completion_date'] | url_encode }}{% elsif _filters['object_events.request_completion_time'] != blank %}&f[object_events.request_completion_time]={{ _filters['object_events.request_completion_time'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "[Event/Object Level] Latest 100 Object Events for Bucket"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.response_status,object_events.error_reason,object_events.request_processing_time&f[object_events.bucket_name]={{ value | url_encode }}{% if request_completion_date._is_selected %}{% if request_completion_date._value != blank %}&f[object_events.request_completion_date]={{ request_completion_date._value | url_encode }}{% endif %}{% elsif _filters['object_events.request_completion_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['object_events.request_completion_date'] | url_encode }}{% elsif _filters['object_events.request_completion_time'] != blank %}&f[object_events.request_completion_time]={{ _filters['object_events.request_completion_time'] | url_encode }}{% endif %}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The name of the Google Cloud Storage (GCS) bucket from which data is being sourced."
  }

  dimension: error_reason {
    label: "Error reason"
    type: string
    sql: ${TABLE}.errorReason ;;
    description: "Explanatory error message provided by Google Cloud Storage (GCS) when a request fails due to rate limiting (HTTP 429 Too Many Requests). This field is populated only for GCS object modification requests, specifically delete, update and create operations."
  }

  dimension: generation {
    label: "Generation"
    type: number
    sql: ${TABLE}.generation ;;
    description: "A unique identifier for each object's version, present regardless of the bucket's versioning configuration."
  }

  dimension: location {
    label: "Location"
    type: string
    sql: ${TABLE}.location ;;
    drill_fields: [project_attributes.project_id, bucket_name]
    description: "The region or multi-region location of the source Google Cloud Storage (GCS) object."
  }

  dimension: object_name {
    label: "Object name"
    type: string
    sql: ${TABLE}.objectName ;;
    link: {
      label: "Open Object in Google Cloud Console"
      url: "{% assign _proj_q = '' %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}{% assign _proj_q = project_attributes.project_id._value | url_encode | prepend: '?project=' %}{% endif %}{% endif %}{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}https://console.cloud.google.com/storage/browser/_details/{{ bucket_name._value | encode_uri }}/{{ value | encode_uri }}{{ _proj_q }}{% endif %}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    link: {
      label: "Inspect Object Metadata & Encryption (Object Attributes)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_attributes?fields=object_attributes.bucket_name,object_attributes.object_name,object_attributes.storage_class,object_attributes.object_encryption_type_formatted,object_attributes.size,object_attributes.object_status,object_attributes.read_public_access&f[object_attributes.object_name]={{ value | url_encode }}&limit=100{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_attributes.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['object_events.bucket_name'] != blank %}&f[object_attributes.bucket_name]={{ _filters['object_events.bucket_name'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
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

  dimension: request_bytes {
    label: "Data ingress"
    type: number
    sql:
      {% if size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif size_unit._parameter_value == "MiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 2))
      {% elsif size_unit._parameter_value == "KiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (1024)
      {% else %}
        CAST(${TABLE}.requestBytes AS FLOAT64)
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
    description: "The volume of data sent from the client to the server (ingress) in the request body. This typically represents upload size. The displayed unit (e.g., GiB, MiB) is controlled by the 'Size Unit' parameter."
  }

  dimension: request_host {
    label: "Request host"
    type: string
    sql: ${TABLE}.requestHost ;;
    description: "Host header value from the original HTTP request. This indicates the domain name that the client was trying to reach (e.g., storage.googleapis.com)"
  }

  dimension: request_http_method {
    label: "Request HTTP method"
    type: string
    sql: ${TABLE}.requestHttpMethod ;;
    description: "The specific HTTP method (e.g., POST, PUT, PATCH, DELETE) used by the client when sending the request. This method determines the intended operation on the requested source."
  }

  dimension: request_id {
    label: "Request ID"
    type: string
    sql: ${TABLE}.requestId ;;
    description: "The unique identifier generated and assigned by Google Cloud Storage (GCS) to a particular transaction."
  }

  dimension: request_operation {
    label: "Request operation"
    type: string
    sql: ${TABLE}.requestOperation ;;
    drill_fields: [bucket_name]
    link: {
      label: "Daily Request Volume by Response Status (Time-Series)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"200 - object_events.total_requests\":\"#7CB342\",\"204 - object_events.total_requests\":\"#4CAF50\",\"400 - object_events.total_requests\":\"#F9AB00\",\"401 - object_events.total_requests\":\"#FFB300\",\"403 - object_events.total_requests\":\"#FB8C00\",\"404 - object_events.total_requests\":\"#FDD835\",\"429 - object_events.total_requests\":\"#E8710A\",\"500 - object_events.total_requests\":\"#EA4335\",\"502 - object_events.total_requests\":\"#D93025\",\"503 - object_events.total_requests\":\"#B31412\"},\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_date,object_events.response_status_string,object_events.total_requests&pivots=object_events.response_status_string&column_limit=8&f[object_events.request_operation]={{ value | url_encode }}{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['object_events.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['object_events.bucket_name'] | url_encode }}{% endif %}{% if request_completion_date._is_selected %}{% if request_completion_date._value != blank %}&f[object_events.request_completion_date]={{ request_completion_date._value | url_encode }}{% endif %}{% elsif _filters['object_events.request_completion_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['object_events.request_completion_date'] | url_encode }}{% elsif _filters['object_events.request_completion_time'] != blank %}&f[object_events.request_completion_time]={{ _filters['object_events.request_completion_time'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "Daily Error Status Trend: HTTP >= 400 (Stacked Time-Series)"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"stacking\":\"normal\",\"show_totals_labels\":true,\"series_colors\":{\"400 - object_events.total_errors\":\"#F9AB00\",\"401 - object_events.total_errors\":\"#FFB300\",\"403 - object_events.total_errors\":\"#FB8C00\",\"404 - object_events.total_errors\":\"#FDD835\",\"429 - object_events.total_errors\":\"#E8710A\",\"500 - object_events.total_errors\":\"#EA4335\",\"502 - object_events.total_errors\":\"#EA4335\",\"503 - object_events.total_errors\":\"#B31412\"},\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_date,object_events.response_status_string,object_events.total_errors&pivots=object_events.response_status_string&column_limit=8&f[object_events.request_operation]={{ value | url_encode }}&f[object_events.response_status]=%3E%3D400{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['object_events.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['object_events.bucket_name'] | url_encode }}{% endif %}{% if request_completion_date._is_selected %}{% if request_completion_date._value != blank %}&f[object_events.request_completion_date]={{ request_completion_date._value | url_encode }}{% endif %}{% elsif _filters['object_events.request_completion_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['object_events.request_completion_date'] | url_encode }}{% elsif _filters['object_events.request_completion_time'] != blank %}&f[object_events.request_completion_time]={{ _filters['object_events.request_completion_time'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "Error Reasons Breakdown — Non-Null 429 Reasons (Ranked Horizontal Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_errors\":\"#6A1B9A\"},\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.error_reason,object_events.total_errors&f[object_events.request_operation]={{ value | url_encode }}&f[object_events.error_reason]=-NULL{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['object_events.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['object_events.bucket_name'] | url_encode }}{% endif %}{% if request_completion_date._is_selected %}{% if request_completion_date._value != blank %}&f[object_events.request_completion_date]={{ request_completion_date._value | url_encode }}{% endif %}{% elsif _filters['object_events.request_completion_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['object_events.request_completion_date'] | url_encode }}{% elsif _filters['object_events.request_completion_time'] != blank %}&f[object_events.request_completion_time]={{ _filters['object_events.request_completion_time'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_errors+desc&limit=15"
    }
    link: {
      label: "[Event/Object Level] Latest 100 Object Events for Operation"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.response_status,object_events.error_reason,object_events.request_processing_time&f[object_events.request_operation]={{ value | url_encode }}{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['object_events.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['object_events.bucket_name'] | url_encode }}{% endif %}{% if request_completion_date._is_selected %}{% if request_completion_date._value != blank %}&f[object_events.request_completion_date]={{ request_completion_date._value | url_encode }}{% endif %}{% elsif _filters['object_events.request_completion_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['object_events.request_completion_date'] | url_encode }}{% elsif _filters['object_events.request_completion_time'] != blank %}&f[object_events.request_completion_time]={{ _filters['object_events.request_completion_time'] | url_encode }}{% endif %}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "Categorizes the type of operation performed on the storage object."
  }

  dimension: request_processing_time {
    label: "Request processing time (ms)"
    type: number
    value_format: "#,##0.0"
    sql: ${TABLE}.requestProcessingTimeMicros / 1000 ;;
    description: "The total duration (in milliseconds) taken to process the request. Calculated by converting microseconds from the raw source data."
  }

  dimension: request_referrer {
    label: "Request referrer"
    type: string
    sql: ${TABLE}.requestReferrer ;;
    description: "Identifies the source URL where the request originated. This field can be used to track which websites or applications are driving traffic to the object."
  }

  dimension: response_bytes {
    label: "Data egress"
    type: number
    sql:
      {% if size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif size_unit._parameter_value == "MiB" %}
        CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 2))
      {% elsif size_unit._parameter_value == "KiB" %}
        CAST(${TABLE}.responseBytes AS FLOAT64) / (1024)
      {% else %}
        CAST(${TABLE}.responseBytes AS FLOAT64)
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
    description: "The volume of data sent from the server to the client (egress) in response to the request. The displayed unit (e.g., GiB, MiB) is controlled by the 'Size Unit' parameter."
  }

  dimension: response_status {
    label: "Response status"
    type: number
    sql: ${TABLE}.responseStatus ;;
    drill_fields: [request_operation, bucket_name]
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if value >= 500 %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FCE8E6;color:#C5221F;">{{ rendered_value }}</span>
      {% elsif value == 429 %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FEEFE3;color:#944C00;">{{ rendered_value }}</span>
      {% elsif value >= 400 %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FEF7E0;color:#9A5B00;">{{ rendered_value }}</span>
      {% elsif value >= 300 %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#E8F0FE;color:#1967D2;">{{ rendered_value }}</span>
      {% elsif value >= 200 %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#E6F4EA;color:#137333;">{{ rendered_value }}</span>
      {% else %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#F1F3F4;color:#5F6368;">{{ rendered_value }}</span>
      {% endif %} 
      </a>
    ;;
    link: {
      label: "Daily Request Trend for This HTTP Status (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_requests\":\"#1A73E8\"},\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_date,object_events.total_requests&f[object_events.response_status]={{ value | url_encode }}{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['object_events.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['object_events.bucket_name'] | url_encode }}{% endif %}{% if request_completion_date._is_selected %}{% if request_completion_date._value != blank %}&f[object_events.request_completion_date]={{ request_completion_date._value | url_encode }}{% endif %}{% elsif _filters['object_events.request_completion_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['object_events.request_completion_date'] | url_encode }}{% elsif _filters['object_events.request_completion_time'] != blank %}&f[object_events.request_completion_time]={{ _filters['object_events.request_completion_time'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "Error Reasons Breakdown — Non-Null Reasons (Ranked Horizontal Bar)"
      url: "{% assign _bkt_f = '' %}{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}{% assign _bkt_f = bucket_name._value | url_encode | prepend: '&f[object_events.bucket_name]=' %}{% endif %}{% elsif _filters['object_events.bucket_name'] != blank %}{% assign _bkt_f = _filters['object_events.bucket_name'] | url_encode | prepend: '&f[object_events.bucket_name]=' %}{% endif %}{% assign _dt_f = '' %}{% if request_completion_date._is_selected %}{% if request_completion_date._value != blank %}{% assign _dt_f = request_completion_date._value | url_encode | prepend: '&f[object_events.request_completion_date]=' %}{% endif %}{% elsif _filters['object_events.request_completion_date'] != blank %}{% assign _dt_f = _filters['object_events.request_completion_date'] | url_encode | prepend: '&f[object_events.request_completion_date]=' %}{% elsif _filters['object_events.request_completion_time'] != blank %}{% assign _dt_f = _filters['object_events.request_completion_time'] | url_encode | prepend: '&f[object_events.request_completion_time]=' %}{% endif %}{% if value >= 400 %}{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_errors\":\"#6A1B9A\"},\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.error_reason,object_events.total_errors&f[object_events.response_status]={{ value | url_encode }}&f[object_events.error_reason]=-NULL{{ _bkt_f }}{{ _dt_f }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_errors+desc&limit=15{% endif %}"
    }
    link: {
      label: "[Event/Object Level] Latest 100 Object Events for This HTTP Status"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.response_status,object_events.error_reason,object_events.request_processing_time&f[object_events.response_status]={{ value | url_encode }}{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['object_events.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['object_events.bucket_name'] | url_encode }}{% endif %}{% if request_completion_date._is_selected %}{% if request_completion_date._value != blank %}&f[object_events.request_completion_date]={{ request_completion_date._value | url_encode }}{% endif %}{% elsif _filters['object_events.request_completion_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['object_events.request_completion_date'] | url_encode }}{% elsif _filters['object_events.request_completion_time'] != blank %}&f[object_events.request_completion_time]={{ _filters['object_events.request_completion_time'] | url_encode }}{% endif %}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The HTTP code indicating the success or failure of the GCS operation (e.g., 200, 400, 500)."
  }

  dimension: size {
    label: "Object size"
    type: number
    value_format: "#,##0.00"
    sql:
      {% if size_unit._parameter_value == "PiB" %}
        ${TABLE}.size / (1125899906842624)
      {% elsif size_unit._parameter_value == "TiB" %}
        ${TABLE}.size / (1099511627776)
      {% elsif size_unit._parameter_value == "GiB" %}
        ${TABLE}.size / (1073741824)
      {% elsif size_unit._parameter_value == "MiB" %}
        ${TABLE}.size / (1048576)
      {% elsif size_unit._parameter_value == "KiB" %}
        ${TABLE}.size / (1024)
      {% else %}
        ${TABLE}.size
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
    description: "This dimension shows the object's size, automatically using the best unit (KiB, MiB, etc.) in Looker. For CSV or Sheets downloads, select your preferred unit with the 'Size Unit' parameter."
  }

  dimension: storage_class {
    label: "Storage class"
    type: string
    sql: ${TABLE}.storageClass ;;
    drill_fields: [bucket_name, location]
    description: "The storage class of a Google Cloud Storage (GCS) object. It can be Standard, Nearline, Coldline, Archive or Rapid."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Extra Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: bucket_project_selection {
    hidden: yes
    label_from_parameter: bucket_project_selector
    type: string
    sql:
      {% if bucket_project_selector._parameter_value == "bucket" %}
        ${bucket_name}
      {% elsif bucket_project_selector._parameter_value == "project_name" %}
        ${project_attributes.project_name}
      {% else %}
        ${bucket_name}
      {% endif %};;
    description: "Dynamic dimension where users can select if they want to visualize the Bucket Name or the Project Name."
  }

  dimension: dimension_selection {
    hidden: yes
    label_from_parameter: dimension_selector
    type: string
    sql:
      {% if dimension_selector._parameter_value == "http_method" %}
        ${request_http_method}
      {% elsif dimension_selector._parameter_value == "status" %}
        CAST(${response_status} AS STRING)
      {% elsif dimension_selector._parameter_value == "request_host" %}
        ${request_host}
      {% elsif dimension_selector._parameter_value == "request_operation" %}
        ${request_operation}
      {% elsif dimension_selector._parameter_value == "location" %}
        ${location}
      {% elsif dimension_selector._parameter_value == "storage_class" %}
        ${storage_class}
      {% else %}
        ${request_http_method}
      {% endif %};;
    description: "Dynamic dimension used to facilitate the process of choosing a specific dimension within the GCS Storage Intelligence - Object Events table."
  }

  dimension: is_delete_request {
    label: "Is DELETE request?"
    type: yesno
    description: "A boolean field that describes if the HTTP request method's purpose was intended to delete an object (DELETE)."
    sql: ${request_http_method} = 'DELETE' ;;
  }

  dimension: is_error_request {
    label: "Is an error request?"
    type: yesno
    description: "A boolean field that describes if a request has an error status or not."
    sql: ${response_status} >= 400;;
  }

  dimension: is_put_request {
    label: "Is PUT request?"
    type: yesno
    description: "A boolean field that describes if the HTTP request method's purpose was intended to create an object (PUT)."
    sql: ${request_http_method} = 'PUT' ;;
  }

  dimension: is_too_many_requests_error {
    label: "Is a 429 (too many requests) error?"
    type: yesno
    description: "A boolean field that describes if a request has a 429 (Too Many Requests) error status or not."
    sql: ${response_status} = 429 ;;
  }

  dimension: prefix {
    label: "Object prefix"
    type: string
    sql:
      COALESCE(
        {% if prefix_depth._parameter_value == "1" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){1})')
        {% elsif prefix_depth._parameter_value == "2" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){2})')
        {% elsif prefix_depth._parameter_value == "3" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){3})')
        {% elsif prefix_depth._parameter_value == "4" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){4})')
        {% elsif prefix_depth._parameter_value == "5" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){5})')
        {% elsif prefix_depth._parameter_value == "6" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){6})')
        {% elsif prefix_depth._parameter_value == "7" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){7})')
        {% elsif prefix_depth._parameter_value == "8" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){8})')
        {% elsif prefix_depth._parameter_value == "9" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){9})')
        {% elsif prefix_depth._parameter_value == "10" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){10})')
        {% elsif prefix_depth._parameter_value == "11" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){11})')
        {% elsif prefix_depth._parameter_value == "12" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){12})')
        {% elsif prefix_depth._parameter_value == "13" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){13})')
        {% elsif prefix_depth._parameter_value == "14" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){14})')
        {% elsif prefix_depth._parameter_value == "15" %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^((?:[^/]+/){15})')
        {% else %}
          REGEXP_EXTRACT(${TABLE}.objectName, r'^(.*\/)[^\/]+$')
        {% endif %}
      , "(root / no prefix)");;
    drill_fields: [request_operation]
    link: {
      label: "Open Prefix in Google Cloud Console"
      url: "{% assign _proj_q = '' %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}{% assign _proj_q = project_attributes.project_id._value | url_encode | prepend: '?project=' %}{% endif %}{% endif %}{% if bucket_name._is_selected %}{% if bucket_name._value != blank and value != '(root / no prefix)' and value != blank %}https://console.cloud.google.com/storage/browser/{{ bucket_name._value | encode_uri }}/{{ value | encode_uri | replace: '%2F', '/' }}{{ _proj_q }}{% endif %}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    link: {
      label: "[Event/Object Level] Latest 100 Object Events in Prefix"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.response_status,object_events.error_reason,object_events.request_processing_time&f[object_events.prefix]={{ value | url_encode }}&f[object_events.prefix_depth]={{ prefix_depth._parameter_value | replace: '_', '^_' | url_encode }}{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['object_events.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['object_events.bucket_name'] | url_encode }}{% endif %}{% if request_completion_date._is_selected %}{% if request_completion_date._value != blank %}&f[object_events.request_completion_date]={{ request_completion_date._value | url_encode }}{% endif %}{% elsif _filters['object_events.request_completion_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['object_events.request_completion_date'] | url_encode }}{% elsif _filters['object_events.request_completion_time'] != blank %}&f[object_events.request_completion_time]={{ _filters['object_events.request_completion_time'] | url_encode }}{% endif %}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The Object Prefix dimension displays folder paths up to a specified depth, allowing users to analyze data at desired folder levels. For example, selecting a Prefix Depth of 'Second' shows paths like '/sub-folder1/sub-folder2/'."
  }

  dimension: response_status_string {
    hidden: yes
    label: "Response status - (string)"
    type: string
    sql: CAST(${TABLE}.responseStatus AS STRING) ;;
    description: "The HTTP code indicating the success or failure of the GCS operation (e.g., '200', '400', '500')."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Aid Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimension Group -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension_group: created {
    group_label: "Time created"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.timeCreated ;;
    description: "A timestamp representing the object's creation time"
  }

  dimension_group: request_completion {
    group_label: "Request completion"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, month_name]
    sql: ${TABLE}.requestCompletionTimestamp ;;
    description: "A timestamp representing the request's completion time"
  }

  dimension: request_completion_date_hour {
    group_label: "Request completion"
    label: "Date and hour"
    type: date_time
    sql: TIMESTAMP_TRUNC(${TABLE}.requestCompletionTimestamp, HOUR) ;;
    description: "A timestamp representing the request's completion time"
    html:
      {{ value | date: "%Y-%m-%d %H:00" }} ;;
  }

  dimension: request_completion_dynamic {
    hidden: yes
    label_from_parameter: date_granularity
    group_label: "Request completion"
    description: "Dynamic date field that changes based on the Parameter selection."
    type: date_time

    sql:
      {% if date_granularity._parameter_value == 'date_hour' %}
        TIMESTAMP_TRUNC(${TABLE}.requestCompletionTimestamp, HOUR)
      {% elsif date_granularity._parameter_value == 'date' %}
        TIMESTAMP_TRUNC(${TABLE}.requestCompletionTimestamp, DAY)
      {% elsif date_granularity._parameter_value == 'year_month' %}
        TIMESTAMP_TRUNC(${TABLE}.requestCompletionTimestamp, MONTH)
      {% elsif date_granularity._parameter_value == 'month_name' %}
        TIMESTAMP_TRUNC(${TABLE}.requestCompletionTimestamp, MONTH)
      {% else %}
        TIMESTAMP_TRUNC(${TABLE}.requestCompletionTimestamp, HOUR)
      {% endif %} ;;

    html:
      {% if date_granularity._parameter_value == 'date_hour' %}
        {{ rendered_value | date: "%Y-%m-%d %H:00" }}
      {% elsif date_granularity._parameter_value == 'date' %}
        {{ rendered_value | date: "%Y-%m-%d" }}
      {% elsif date_granularity._parameter_value == 'year_month' %}
        {{ rendered_value | date: "%B %Y" }}
      {% elsif date_granularity._parameter_value == 'month_name' %}
        {{ rendered_value | date: "%B" }}
      {% else %}
        {{ rendered_value }}
      {% endif %} ;;
  }

  dimension: request_completion_year_month {
    hidden: yes
    group_label: "Request completion"
    label: "Year month"
    type: date_time
    sql: TIMESTAMP_TRUNC(${TABLE}.requestCompletionTimestamp, MONTH) ;;
    description: "A timestamp representing the request's completion time"
    html:
      {{ value | date: "%B %Y" }} ;;
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: average_latency_ms {
    group_label: "Request latency"
    label: "Average latency (ms)"
    type: average
    sql: ${request_processing_time} ;;
    value_format_name: dynamic_thousands
    drill_fields: [latency_drill*]
    link: {
      label: "Avg vs P95 Latency by Operation (Grouped Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.average_latency_ms\":\"#1A73E8\",\"object_events.ninety_five_percentile_request_time\":\"#2BB8CA\"},\"y_axes\":[{\"label\":\"Latency (ms)\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"object_events.average_latency_ms\",\"id\":\"object_events.average_latency_ms\",\"name\":\"Average latency (ms)\"},{\"axisId\":\"object_events.ninety_five_percentile_request_time\",\"id\":\"object_events.ninety_five_percentile_request_time\",\"name\":\"95th percentile - request time\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_latency_by_operation._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.average_latency_ms+desc&limit=15"
    }
    link: {
      label: "Top 15 Slowest Buckets by Avg Latency (Ranked Table)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_labels\":{\"object_events.ninety_five_percentile_request_time\":\"P95 latency (ms)\"},\"series_column_widths\":{\"object_events.bucket_name\":250,\"object_events.total_requests\":115,\"object_events.average_latency_ms\":180,\"object_events.ninety_five_percentile_request_time\":180,\"object_events.total_data_ingress\":135,\"object_events.total_errors\":100},\"series_cell_visualizations\":{\"object_events.total_requests\":{\"is_active\":false},\"object_events.total_errors\":{\"is_active\":false},\"object_events.average_latency_ms\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}},\"object_events.ninety_five_percentile_request_time\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E0F7FA\",\"#2BB8CA\"]}}},\"defaults_version\":1}' %}{{ drill_latency_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.average_latency_ms+desc&limit=15"
    }
    link: {
      label: "Latency of Top 15 Busiest Buckets (by Request Volume)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_labels\":{\"object_events.ninety_five_percentile_request_time\":\"P95 latency (ms)\"},\"series_column_widths\":{\"object_events.bucket_name\":250,\"object_events.total_requests\":115,\"object_events.average_latency_ms\":180,\"object_events.ninety_five_percentile_request_time\":180,\"object_events.total_data_ingress\":135,\"object_events.total_errors\":100},\"series_cell_visualizations\":{\"object_events.total_requests\":{\"is_active\":false},\"object_events.total_errors\":{\"is_active\":false},\"object_events.average_latency_ms\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}},\"object_events.ninety_five_percentile_request_time\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E0F7FA\",\"#2BB8CA\"]}}},\"defaults_version\":1}' %}{{ drill_latency_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_requests+desc&limit=15"
    }
    link: {
      label: "Daily Latency Trend: Avg vs P95 (Dual Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_events.average_latency_ms\":\"#1A73E8\",\"object_events.ninety_five_percentile_request_time\":\"#2BB8CA\"},\"y_axes\":[{\"label\":\"Latency (ms)\",\"orientation\":\"left\",\"series\":[{\"axisId\":\"object_events.average_latency_ms\",\"id\":\"object_events.average_latency_ms\",\"name\":\"Average latency (ms)\"},{\"axisId\":\"object_events.ninety_five_percentile_request_time\",\"id\":\"object_events.ninety_five_percentile_request_time\",\"name\":\"95th percentile - request time\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_latency_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "[Event/Object Level] Top 100 Slowest Object Events (with Size)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_slowest_events._link | replace: '&limit=500', '' }}&sorts=object_events.request_processing_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The average time in milliseconds (ms) the server took to process requests. This measures the duration from receiving the request until the response is completed."
  }

  measure: ninety_five_percentile_request_time {
    group_label: "Request latency"
    label: "95th percentile - request time"
    type: percentile
    percentile: 95
    sql: ${request_processing_time} ;;
    value_format_name: dynamic_thousands
    drill_fields: [latency_drill*]
    link: {
      label: "Avg vs P95 Latency by Operation (Grouped Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.average_latency_ms\":\"#1A73E8\",\"object_events.ninety_five_percentile_request_time\":\"#2BB8CA\"},\"y_axes\":[{\"label\":\"Latency (ms)\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"object_events.average_latency_ms\",\"id\":\"object_events.average_latency_ms\",\"name\":\"Average latency (ms)\"},{\"axisId\":\"object_events.ninety_five_percentile_request_time\",\"id\":\"object_events.ninety_five_percentile_request_time\",\"name\":\"95th percentile - request time\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_latency_by_operation._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.ninety_five_percentile_request_time+desc&limit=15"
    }
    link: {
      label: "Top 15 Slowest Buckets by P95 Latency (Ranked Table)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_labels\":{\"object_events.ninety_five_percentile_request_time\":\"P95 latency (ms)\"},\"series_column_widths\":{\"object_events.bucket_name\":250,\"object_events.total_requests\":115,\"object_events.average_latency_ms\":180,\"object_events.ninety_five_percentile_request_time\":180,\"object_events.total_data_ingress\":135,\"object_events.total_errors\":100},\"series_cell_visualizations\":{\"object_events.total_requests\":{\"is_active\":false},\"object_events.total_errors\":{\"is_active\":false},\"object_events.average_latency_ms\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}},\"object_events.ninety_five_percentile_request_time\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E0F7FA\",\"#2BB8CA\"]}}},\"defaults_version\":1}' %}{{ drill_latency_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.ninety_five_percentile_request_time+desc&limit=15"
    }
    link: {
      label: "Latency of Top 15 Busiest Buckets (by Request Volume)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_labels\":{\"object_events.ninety_five_percentile_request_time\":\"P95 latency (ms)\"},\"series_column_widths\":{\"object_events.bucket_name\":250,\"object_events.total_requests\":115,\"object_events.average_latency_ms\":180,\"object_events.ninety_five_percentile_request_time\":180,\"object_events.total_data_ingress\":135,\"object_events.total_errors\":100},\"series_cell_visualizations\":{\"object_events.total_requests\":{\"is_active\":false},\"object_events.total_errors\":{\"is_active\":false},\"object_events.average_latency_ms\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}},\"object_events.ninety_five_percentile_request_time\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E0F7FA\",\"#2BB8CA\"]}}},\"defaults_version\":1}' %}{{ drill_latency_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_requests+desc&limit=15"
    }
    link: {
      label: "Daily P95 Latency Trend: Avg vs P95 (Dual Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_events.average_latency_ms\":\"#1A73E8\",\"object_events.ninety_five_percentile_request_time\":\"#2BB8CA\"},\"y_axes\":[{\"label\":\"Latency (ms)\",\"orientation\":\"left\",\"series\":[{\"axisId\":\"object_events.average_latency_ms\",\"id\":\"object_events.average_latency_ms\",\"name\":\"Average latency (ms)\"},{\"axisId\":\"object_events.ninety_five_percentile_request_time\",\"id\":\"object_events.ninety_five_percentile_request_time\",\"name\":\"95th percentile - request time\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_latency_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "[Event/Object Level] Top 100 Slowest Object Events (with Size)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_slowest_events._link | replace: '&limit=500', '' }}&sorts=object_events.request_processing_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The maximum processing time for the fastest 95% of requests. This means only the slowest 5% of requests took longer than this value, making it a key indicator of 'worst-case' performance."
  }

  measure: selected_measure {
    hidden: yes
    group_label: "Dynamic metrics"
    label_from_parameter: aggregate_function
    type: number
    value_format: "#,##0"
    sql:
      {% if aggregate_function._parameter_value == "total_requests" %}
        ${total_requests}
      {% elsif aggregate_function._parameter_value == "total_post_requests" %}
        ${total_post_requests}
      {% elsif aggregate_function._parameter_value == "total_put_requests" %}
        ${total_put_requests}
      {% elsif aggregate_function._parameter_value == "total_patch_requests" %}
        ${total_patch_requests}
      {% elsif aggregate_function._parameter_value == "total_delete_requests" %}
        ${total_delete_requests}
      {% elsif aggregate_function._parameter_value == "ninety_five_percentile_request_time" %}
        ${ninety_five_percentile_request_time}
      {% elsif aggregate_function._parameter_value == "total_success_requests" %}
        ${total_success_requests}
      {% elsif aggregate_function._parameter_value == "total_errors" %}
        ${total_errors}
      {% elsif aggregate_function._parameter_value == "total_client_errors" %}
        ${total_client_errors}
      {% elsif aggregate_function._parameter_value == "total_server_errors" %}
        ${total_server_errors}
      {% else %}
        ${total_requests}
      {% endif %};;
    drill_fields: [bucket_name, request_operation, selected_measure, average_latency_ms]
    link: {
      label: "Top 25 Buckets by Selected Event Metric (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_events.selected_measure\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_selected_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.selected_measure+desc&limit=25"
    }
    link: {
      label: "Daily Selected Event Metric Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_events.selected_measure\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_selected_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "[Event/Object Level] Latest 100 Object Events"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "Dynamic measure that updates the calculation logic based on the 'Aggregate Function' parameter. Use this to toggle between different metrics (e.g., Total Requests, Error Counts, Latency) in a single visualization."
  }

  measure: total_client_errors {
    group_label: "Request status"
    type: count
    filters: [
      response_status: ">= 400 AND < 500"
    ]
    drill_fields: [client_error_drill*]
    link: {
      label: "Daily Client Errors by HTTP Status (Stacked Column)"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"stacking\":\"normal\",\"show_totals_labels\":true,\"series_colors\":{\"400 - object_events.total_client_errors\":\"#F9AB00\",\"401 - object_events.total_client_errors\":\"#FFB300\",\"403 - object_events.total_client_errors\":\"#FB8C00\",\"404 - object_events.total_client_errors\":\"#FDD835\",\"429 - object_events.total_client_errors\":\"#E8710A\"},\"defaults_version\":1}' %}{{ drill_client_errors_by_status_over_time._link | replace: '&limit=500', '' }}&pivots=object_events.response_status_string&f[object_events.response_status]=%3E%3D400%20AND%20%3C500&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "Top 25 Buckets by Client Errors (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_client_errors\":\"#F9AB00\"},\"defaults_version\":1}' %}{{ drill_client_errors_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_client_errors+desc&limit=25"
    }
    link: {
      label: "Client Errors by Operation (Column Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_client_errors\":\"#F9AB00\"},\"defaults_version\":1}' %}{{ drill_client_errors_by_op._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_client_errors+desc&limit=25"
    }
    link: {
      label: "[Event/Object Level] Latest 100 Client Error Events (HTTP 4xx)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&f[object_events.response_status]=%3E%3D400%20AND%20%3C500&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "Count of requests with a 4xx response status"
    value_format_name: dynamic_thousands
  }

  measure: total_created_storage_size {
    group_label: "Operations"
    label: "Total created storage size"
    type: sum
    value_format: "#,##0.00"
    filters: [request_http_method: "PUT"]
    sql:
      {% if size_unit._parameter_value == "PiB" %}
        ${TABLE}.size / (POW(1024, 5))
      {% elsif size_unit._parameter_value == "TiB" %}
        ${TABLE}.size / (POW(1024, 4))
      {% elsif size_unit._parameter_value == "GiB" %}
        ${TABLE}.size / (POW(1024, 3))
      {% elsif size_unit._parameter_value == "MiB" %}
        ${TABLE}.size / (POW(1024, 2))
      {% elsif size_unit._parameter_value == "KiB" %}
        ${TABLE}.size / (1024)
      {% else %}
        ${TABLE}.size
      {% endif %};;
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
    drill_fields: [bucket_name, storage_class, request_operation, total_put_requests, total_created_storage_size]
    link: {
      label: "Daily Created Storage Size Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_created_storage_size\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_created_size_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "[Event/Object Level] Latest 100 Object Create Events (PUT)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&f[object_events.request_http_method]=PUT&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "A measure that displays the storage size sum for all the objects that were created. It uses the best Unit (KiB, MiB, etc.) in Looker. For CSV or sheets downloads, select your preferred unit with the 'Size Unit' parameter."
  }

  measure: total_data_egress {
    group_label: "Data transfer"
    label: "Total data egress"
    type: sum
    value_format_name: dynamic_thousands_2
    sql:
      {% if size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif size_unit._parameter_value == "MiB" %}
        CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 2))
      {% elsif size_unit._parameter_value == "KiB" %}
        CAST(${TABLE}.responseBytes AS FLOAT64) / (1024)
      {% else %}
        CAST(${TABLE}.responseBytes AS FLOAT64)
      {% endif %};;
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
    drill_fields: [egress_drill*]
    link: {
      label: "Top 25 Buckets by Event Egress (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_data_egress\":\"#1A73E8\"},\"y_axes\":[{\"label\":\"Total Data Egress (' | append: size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"object_events.total_data_egress\",\"id\":\"object_events.total_data_egress\",\"name\":\"Total Data Egress\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_egress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_data_egress+desc&limit=25"
    }
    link: {
      label: "Daily Event Ingress vs Egress (Dual Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"y_axes\":[{\"label\":\"Data Egress\",\"orientation\":\"left\",\"series\":[{\"id\":\"object_events.total_data_egress\",\"name\":\"Total data egress\",\"axisId\":\"object_events.total_data_egress\"}],\"showLabels\":true,\"showValues\":true},{\"label\":\"Data Ingress\",\"orientation\":\"right\",\"series\":[{\"id\":\"object_events.total_data_ingress\",\"name\":\"Total data ingress\",\"axisId\":\"object_events.total_data_ingress\"}],\"showLabels\":true,\"showValues\":true}],\"series_colors\":{\"object_events.total_data_ingress\":\"#7CB342\",\"object_events.total_data_egress\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_egress_vs_ingress_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "[Event/Object Level] Latest 100 Object Egress Events"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The total volume of outbound data sent from Google Cloud Storage to clients or other services. The displayed unit (e.g., GiB, MiB) is controlled by the 'Size Unit' parameter."
  }

  measure: total_data_ingress {
    group_label: "Data transfer"
    label: "Total data ingress"
    type: sum
    value_format_name: dynamic_thousands_2
    sql:
      {% if size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif size_unit._parameter_value == "MiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 2))
      {% elsif size_unit._parameter_value == "KiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (1024)
      {% else %}
        CAST(${TABLE}.requestBytes AS FLOAT64)
      {% endif %};;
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
    drill_fields: [throughput_drill*]
    link: {
      label: "Daily Event Ingress vs Egress (Dual Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"y_axes\":[{\"label\":\"Data Egress\",\"orientation\":\"left\",\"series\":[{\"id\":\"object_events.total_data_egress\",\"name\":\"Total data egress\",\"axisId\":\"object_events.total_data_egress\"}],\"showLabels\":true,\"showValues\":true},{\"label\":\"Data Ingress\",\"orientation\":\"right\",\"series\":[{\"id\":\"object_events.total_data_ingress\",\"name\":\"Total data ingress\",\"axisId\":\"object_events.total_data_ingress\"}],\"showLabels\":true,\"showValues\":true}],\"series_colors\":{\"object_events.total_data_ingress\":\"#7CB342\",\"object_events.total_data_egress\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_egress_vs_ingress_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "[Event/Object Level] Latest 100 Object Ingress Events"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The total volume of inbound data received by Google Cloud Storage from clients (uploads). The displayed unit (e.g., GiB, MiB) is controlled by the 'Size Unit' parameter."
  }

  measure: total_delete_requests {
    value_format_name: decimal_0
    group_label: "Operations"
    label: "Total DELETE requests"
    type: count
    filters: [
      request_http_method: "DELETE"
    ]
    drill_fields: [http_method_drill*]
    link: {
      label: "Daily DELETE Requests Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_delete_requests\":\"#EA4335\"},\"defaults_version\":1}' %}{{ drill_delete_requests_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "[Event/Object Level] Latest 100 DELETE Object Events"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&f[object_events.request_http_method]=DELETE&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The total number of requests made to permanently remove objects from storage. This counts all DELETE attempts, including those that may have failed due to permissions or errors."
  }

  measure: total_deleted_storage_size {
    group_label: "Operations"
    label: "Total deleted storage size"
    type: sum
    value_format: "#,##0.00"
    filters: [request_http_method: "DELETE"]
    sql:
      {% if size_unit._parameter_value == "PiB" %}
        ${TABLE}.size / (POW(1024, 5))
      {% elsif size_unit._parameter_value == "TiB" %}
        ${TABLE}.size / (POW(1024, 4))
      {% elsif size_unit._parameter_value == "GiB" %}
        ${TABLE}.size / (POW(1024, 3))
      {% elsif size_unit._parameter_value == "MiB" %}
        ${TABLE}.size / (POW(1024, 2))
      {% elsif size_unit._parameter_value == "KiB" %}
        ${TABLE}.size / (1024)
      {% else %}
        ${TABLE}.size
      {% endif %};;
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
    drill_fields: [bucket_name, storage_class, request_operation, total_delete_requests, total_deleted_storage_size]
    link: {
      label: "Daily Deleted Storage Size Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_deleted_storage_size\":\"#EA4335\"},\"defaults_version\":1}' %}{{ drill_deleted_size_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "[Event/Object Level] Latest 100 DELETE Object Events"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&f[object_events.request_http_method]=DELETE&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "A measure that displays the storage size sum for all the objects that were deleted. It uses the best Unit (KiB, MiB, etc.) in Looker. For CSV or sheets downloads, select your preferred unit with the 'Size Unit' parameter."
  }

  measure: total_errors {
    group_label: "Request status"
    label: "Total errors"
    type: count
    filters: [
      response_status: ">= 400"
    ]
    drill_fields: [error_drill*]
    link: {
      label: "Daily Errors by HTTP Status (Stacked Column)"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"stacking\":\"normal\",\"show_totals_labels\":true,\"series_colors\":{\"400 - object_events.total_errors\":\"#F9AB00\",\"401 - object_events.total_errors\":\"#FFB300\",\"403 - object_events.total_errors\":\"#FB8C00\",\"404 - object_events.total_errors\":\"#FDD835\",\"429 - object_events.total_errors\":\"#E8710A\",\"500 - object_events.total_errors\":\"#EA4335\",\"502 - object_events.total_errors\":\"#EA4335\",\"503 - object_events.total_errors\":\"#B31412\"},\"defaults_version\":1}' %}{{ drill_errors_by_status_over_time._link | replace: '&limit=500', '' }}&pivots=object_events.response_status_string&column_limit=8&f[object_events.response_status]=%3E%3D400&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "Top 25 Buckets by Event Errors (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_errors\":\"#EA4335\"},\"defaults_version\":1}' %}{{ drill_errors_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_errors+desc&limit=25"
    }
    link: {
      label: "[Event/Object Level] Latest 100 Failed Events (HTTP >= 400)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&f[object_events.response_status]=%3E%3D400&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The total number of failed requests. This includes both Client errors (4xx, such as 'Not Found' or 'Unauthorized') and Server errors (5xx, such as 'Internal Server Error')."
    value_format_name: dynamic_thousands
  }

  measure: total_patch_requests {
    value_format_name: decimal_0
    group_label: "Operations"
    label: "Total PATCH requests"
    type: count
    filters: [
      request_http_method: "PATCH"
    ]
    drill_fields: [http_method_drill*]
    link: {
      label: "Daily PATCH Requests Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_patch_requests\":\"#F9AB00\"},\"defaults_version\":1}' %}{{ drill_patch_requests_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "[Event/Object Level] Latest 100 PATCH Object Events"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&f[object_events.request_http_method]=PATCH&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The total number of requests made to partially update object metadata. Unlike PUT, which replaces an object, PATCH is typically used for targeted modifications to existing resources."
  }

  measure: total_post_requests {
    value_format_name: decimal_0
    group_label: "Operations"
    label: "Total POST requests"
    type: count
    filters: [
      request_http_method: "POST"
    ]
    drill_fields: [http_method_drill*]
    link: {
      label: "Daily POST Requests Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_post_requests\":\"#2BB8CA\"},\"defaults_version\":1}' %}{{ drill_post_requests_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "[Event/Object Level] Latest 100 POST Object Events"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&f[object_events.request_http_method]=POST&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The total number of requests used to create new resources (objects)."
  }

  measure: total_put_requests {
    value_format_name: decimal_0
    group_label: "Operations"
    label: "Total PUT requests"
    type: count
    filters: [
      request_http_method: "PUT"
    ]
    drill_fields: [http_method_drill*]
    link: {
      label: "Daily PUT Requests Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_put_requests\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_put_requests_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "[Event/Object Level] Latest 100 PUT Object Events"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&f[object_events.request_http_method]=PUT&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The total number of requests made to upload or replace an entire object. This is the standard method used for uploading files and updating existing objects by overwriting them entirely."
  }

  measure: total_requests {
    group_label: "Traffic overview"
    label: "Total requests"
    type: count_distinct
    sql: ${request_id}  ;;
    drill_fields: [detail*]
    link: {
      label: "Top 25 Buckets by Event Requests (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_requests\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_requests_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_requests+desc&limit=25"
    }
    link: {
      label: "Daily Event Request Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_requests\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_requests_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "[Event/Object Level] Latest 100 Failed Requests (HTTP >= 400)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&f[object_events.is_error_request]=Yes&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "[Event/Object Level] Latest 100 Object Events"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The total number of unique operations processed by Google Cloud Storage. This uses a distinct count of Request IDs to ensure accurate traffic volume reporting."
    value_format_name: dynamic_thousands
  }

  measure: total_server_errors {
    group_label: "Request status"
    label: "Total server errors"
    type: count
    filters: [
      response_status: ">= 500"
    ]
    drill_fields: [server_error_drill*]
    link: {
      label: "[Event/Object Level] Latest 100 Server Error Events (HTTP >= 500)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&f[object_events.response_status]=%3E%3D500&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Top 25 Buckets by Server Errors (5xx) (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_server_errors\":\"#EA4335\"},\"defaults_version\":1}' %}{{ drill_server_errors_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_server_errors+desc&limit=25"
    }
    link: {
      label: "Daily Server Errors (5xx) Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_server_errors\":\"#EA4335\"},\"defaults_version\":1}' %}{{ drill_server_errors_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    description: "The total number of requests that failed due to server-side issues (HTTP 500-599). High values indicate system instability, such as 'Internal Server Error' (500) or 'Service Unavailable' (503), and typically require immediate investigation."
    value_format_name: dynamic_thousands
  }

  measure: total_storage_size {
    group_label: "Metadata"
    label: "Total storage size"
    type: sum
    value_format: "#,##0.00"
    sql:
      {% if size_unit._parameter_value == "PiB" %}
        ${TABLE}.size / POW(1024, 5)
      {% elsif size_unit._parameter_value == "TiB" %}
        ${TABLE}.size / POW(1024, 4)
      {% elsif size_unit._parameter_value == "GiB" %}
        ${TABLE}.size / POW(1024, 3)
      {% elsif size_unit._parameter_value == "MiB" %}
        ${TABLE}.size / POW(1024, 2)
      {% elsif size_unit._parameter_value == "KiB" %}
        ${TABLE}.size / 1024
      {% else %}
        ${TABLE}.size
      {% endif %};;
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
    drill_fields: [storage_drill*]
    link: {
      label: "[Event/Object Level] Latest 100 Object Events"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The cumulative size of all storage objects associated with the logged events. The unit (e.g., GiB, MiB) is automatically optimized for the UI but can be manually overridden for exports using the 'Size Unit' parameter."
  }

  measure: total_success_requests {
    group_label: "Request status"
    label: "Total success requests"
    type: count
    filters: [
      response_status: ">= 200 AND < 300"
    ]
    drill_fields: [success_drill*]
    link: {
      label: "Daily Successful Requests (2xx) Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_success_requests\":\"#7CB342\"},\"defaults_version\":1}' %}{{ drill_success_requests_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "[Event/Object Level] Latest 100 Successful Events (HTTP 2xx)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&f[object_events.response_status]=%3E%3D200%20AND%20%3C300&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The total number of requests that were successfully received, understood, and accepted by the server (HTTP 200-299). This is the primary indicator of healthy system traffic."
    value_format_name: dynamic_thousands
  }

  measure: total_too_many_requests_errors {
    value_format_name: decimal_0
    group_label: "Request status"
    label: "Total 429 (too many requests errors)"
    type: count
    filters: [
      response_status: "429"
    ]
    drill_fields: [bucket_name, request_operation, response_status, error_reason, total_too_many_requests_errors]
    link: {
      label: "Top 25 Buckets by 429 Errors (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_too_many_requests_errors\":\"#E8710A\"},\"defaults_version\":1}' %}{{ drill_429_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_too_many_requests_errors+desc&limit=25"
    }
    link: {
      label: "[Event/Object Level] Latest 100 Throttled Events (HTTP 429)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_events._link | replace: '&limit=500', '' }}&f[object_events.response_status]=429&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Daily 429 Throttled Requests Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_too_many_requests_errors\":\"#E8710A\"},\"defaults_version\":1}' %}{{ drill_429_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.request_completion_date+asc&limit=90"
    }
    link: {
      label: "Error Reasons Breakdown — Non-Null 429 Reasons (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_events.total_too_many_requests_errors\":\"#6A1B9A\"},\"defaults_version\":1}' %}{{ drill_429_by_error_reason._link | replace: '&limit=500', '' }}&f[object_events.error_reason]=-NULL&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_too_many_requests_errors+desc&limit=15"
    }
    description: "The total number of requests rejected due to rate limiting (HTTP 429). This occurs when a client has sent too many requests in a given amount of time, exceeding the defined quota for the bucket or project."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Aid Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Period over Period (PoP) Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: average_latency_ms_current {
    group_label: "Period-over-Period"
    label: "Average latency (ms) - current period"
    type: average
    sql:
      CASE
        WHEN {% condition analysis_date_filter %} ${request_completion_raw} {% endcondition %}
        THEN ${request_processing_time}
        ELSE NULL
      END ;;
    drill_fields: [pop_avg_latency_drill*]
    value_format_name: dynamic_thousands
    link: {
      label: "PoP Comparison: Current vs Previous Avg Latency (ms) by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.average_latency_ms_current\":\"#1A73E8\",\"object_events.average_latency_ms_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_avg_latency_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.average_latency_ms_current+desc&limit=15"
    }
    description: "The average server processing time (ms) specifically within the selected analysis period."
  }

  measure: average_latency_ms_pop_change {
    group_label: "Period-over-Period"
    label: "Average latency (ms) - PoP change"
    type: number
    sql:
      {% if analysis_date_filter._is_filtered %}
        SAFE_DIVIDE(
          (${average_latency_ms_current} - ${average_latency_ms_previous}),
          ${average_latency_ms_previous}
        )
      {% else %}
        0
      {% endif %} ;;
    value_format_name: percent_2
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if analysis_date_filter._is_filtered %}
        {% if value > 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FCE8E6;color:#C5221F;">+{{ rendered_value }}</span>
        {% elsif value < 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#E6F4EA;color:#137333;">{{ rendered_value }}</span>
        {% else %}
          <span style="color:#5F6368;">{{ rendered_value }}</span>
        {% endif %}
      {% else %}
        <div style="display: none;"></div>
      {% endif %} 
      </a>
    ;;
    drill_fields: [pop_avg_latency_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous Avg Latency (ms) by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.average_latency_ms_current\":\"#1A73E8\",\"object_events.average_latency_ms_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_avg_latency_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.average_latency_ms_current+desc&limit=15"
    }
    description: "The percentage change in average latency compared to the previous period."
  }

  measure: average_latency_ms_previous {
    group_label: "Period-over-Period"
    label: "Average latency (ms) - previous period"
    type: average
    sql:
    {% if analysis_date_filter._is_filtered %}
      CASE
        WHEN ${request_completion_raw} >=
             TIMESTAMP_SUB(CAST({% date_start analysis_date_filter %} AS TIMESTAMP),
             INTERVAL TIMESTAMP_DIFF(CAST({% date_end analysis_date_filter %} AS TIMESTAMP), CAST({% date_start analysis_date_filter %} AS TIMESTAMP), SECOND) SECOND)
        AND ${request_completion_raw} < CAST({% date_start analysis_date_filter %} AS TIMESTAMP)
        THEN ${request_processing_time}
        ELSE NULL
      END
    {% else %}
      NULL
    {% endif %} ;;
    drill_fields: [pop_avg_latency_drill*]
    value_format_name: dynamic_thousands
    description: "The average server processing time (ms) during the timeframe immediately preceding the selected analysis period."
  }

  measure: ninety_five_percentile_request_time_current {
    group_label: "Period-over-Period"
    label: "95th percentile - request time (current period)"
    type: percentile
    percentile: 95
    sql:
      CASE
        WHEN {% condition analysis_date_filter %} ${request_completion_raw} {% endcondition %}
        THEN ${request_processing_time}
        ELSE NULL
      END;;
    drill_fields: [pop_p95_latency_drill*]
    value_format_name: dynamic_thousands
    link: {
      label: "PoP Comparison: Current vs Previous P95 Latency (ms) by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.ninety_five_percentile_request_time_current\":\"#2BB8CA\",\"object_events.ninety_five_percentile_request_time_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_p95_latency_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.ninety_five_percentile_request_time_current+desc&limit=15"
    }
    description: "95th percentile request time for the selected analysis period. The unit is in Milliseconds."
  }

  measure: ninety_five_percentile_request_time_pop_change {
    group_label: "Period-over-Period"
    label: "95th percentile - request time (PoP change)"
    type: number
    sql:
      {% if analysis_date_filter._is_filtered %}
        SAFE_DIVIDE(
          (${ninety_five_percentile_request_time_current} - ${ninety_five_percentile_request_time_previous}),
          ${ninety_five_percentile_request_time_previous}
        )
      {% else %}
        0
      {% endif %};;
    value_format_name: percent_2
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if analysis_date_filter._is_filtered %}
        {% if value > 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FCE8E6;color:#C5221F;">+{{ rendered_value }}</span>
        {% elsif value < 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#E6F4EA;color:#137333;">{{ rendered_value }}</span>
        {% else %}
          <span style="color:#5F6368;">{{ rendered_value }}</span>
        {% endif %}
      {% else %}
        <div style="display: none;"></div>
      {% endif %} 
      </a>
    ;;
    drill_fields: [pop_p95_latency_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous P95 Latency (ms) by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.ninety_five_percentile_request_time_current\":\"#2BB8CA\",\"object_events.ninety_five_percentile_request_time_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_p95_latency_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.ninety_five_percentile_request_time_current+desc&limit=15"
    }
    description: "Percentage change in the 95th percentile request time vs the previous period."
  }

  measure: ninety_five_percentile_request_time_previous {
    group_label: "Period-over-Period"
    label: "95th percentile - request time (previous period)"
    type: percentile
    percentile: 95
    sql:
      {% if analysis_date_filter._is_filtered %}
      CASE
        WHEN ${request_completion_raw} >=
          TIMESTAMP_SUB(CAST({% date_start analysis_date_filter %} AS TIMESTAMP),
          INTERVAL TIMESTAMP_DIFF(CAST({% date_end analysis_date_filter %} AS TIMESTAMP), CAST({% date_start analysis_date_filter %} AS TIMESTAMP), SECOND) SECOND)
        AND
          ${request_completion_raw} < CAST({% date_start analysis_date_filter %} AS TIMESTAMP)
        THEN ${request_processing_time}
        ELSE NULL
      END
      {% else %}
        NULL
      {% endif %} ;;
    drill_fields: [pop_p95_latency_drill*]
    value_format_name: dynamic_thousands
    description: "95th percentile request time for the period immediately preceding the selection."
  }

  measure: total_client_errors_current {
    group_label: "Period-over-Period"
    label: "Total client errors (current period)"
    type: sum
    sql:
    CASE
      WHEN {% condition analysis_date_filter %} ${request_completion_raw} {% endcondition %}
      AND ${response_status} >= 400 AND ${response_status} < 500
      THEN 1
      ELSE 0
    END ;;
    drill_fields: [pop_client_errors_drill*]
    value_format_name: dynamic_thousands
    link: {
      label: "PoP Comparison: Current vs Previous Client Errors (4xx) by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.total_client_errors_current\":\"#F9AB00\",\"object_events.total_client_errors_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_client_errors_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_client_errors_current+desc&limit=15"
    }
    description: "The total number of client-side failed requests (HTTP 4xx) specifically within the selected analysis period."
  }

  measure: total_client_errors_pop_change {
    group_label: "Period-over-Period"
    label: "Total client errors (PoP change)"
    type: number
    sql:
    {% if analysis_date_filter._is_filtered %}
      SAFE_DIVIDE(
        (${total_client_errors_current} - ${total_client_errors_previous}),
        ${total_client_errors_previous}
      )
    {% else %}
      0
    {% endif %} ;;
    value_format_name: percent_2
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if analysis_date_filter._is_filtered %}
        {% if value > 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FCE8E6;color:#C5221F;">+{{ rendered_value }}</span>
        {% elsif value < 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#E6F4EA;color:#137333;">{{ rendered_value }}</span>
        {% else %}
          <span style="color:#5F6368;">{{ rendered_value }}</span>
        {% endif %}
      {% else %}
        <div style="display: none;"></div>
      {% endif %} 
      </a>
    ;;
    drill_fields: [pop_client_errors_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous Client Errors (4xx) by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.total_client_errors_current\":\"#F9AB00\",\"object_events.total_client_errors_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_client_errors_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_client_errors_current+desc&limit=15"
    }
    description: "The percentage change in client errors (4xx) compared to the previous period."
  }

  measure: total_client_errors_previous {
    group_label: "Period-over-Period"
    label: "Total client errors (previous period)"
    type: sum
    sql:
      {% if analysis_date_filter._is_filtered %}
    CASE
      WHEN ${request_completion_raw} >=
           TIMESTAMP_SUB(CAST({% date_start analysis_date_filter %} AS TIMESTAMP),
           INTERVAL TIMESTAMP_DIFF(CAST({% date_end analysis_date_filter %} AS TIMESTAMP), CAST({% date_start analysis_date_filter %} AS TIMESTAMP), SECOND) SECOND)
      AND ${request_completion_raw} < CAST({% date_start analysis_date_filter %} AS TIMESTAMP)
      AND ${response_status} >= 400 AND ${response_status} < 500
      THEN 1
      ELSE 0
    END
      {% else %}
        NULL
      {% endif %} ;;
    drill_fields: [pop_client_errors_drill*]
    value_format_name: dynamic_thousands
    description: "The total number of client-side failed requests (HTTP 4xx) during the timeframe immediately preceding the selected analysis period."
  }

  measure: total_data_egress_current {
    group_label: "Period-over-Period"
    label: "Total data egress (current period)"
    type: sum
    sql:
      {% if analysis_date_filter._is_filtered %}
        CASE WHEN
          {% condition analysis_date_filter %} ${request_completion_raw} {% endcondition %}
        THEN
          {% if size_unit._parameter_value == "PiB" %}
            CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 5))
          {% elsif size_unit._parameter_value == "TiB" %}
            CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 4))
          {% elsif size_unit._parameter_value == "GiB" %}
            CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 3))
          {% elsif size_unit._parameter_value == "MiB" %}
            CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 2))
          {% elsif size_unit._parameter_value == "KiB" %}
            CAST(${TABLE}.responseBytes AS FLOAT64) / (1024)
          {% else %}
            CAST(${TABLE}.responseBytes AS FLOAT64)
          {% endif %}
        ELSE 0
        END
      {% else %}
        {% if size_unit._parameter_value == "PiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 5))
        {% elsif size_unit._parameter_value == "TiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 4))
        {% elsif size_unit._parameter_value == "GiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 3))
        {% elsif size_unit._parameter_value == "MiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 2))
        {% elsif size_unit._parameter_value == "KiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (1024)
        {% else %}
          CAST(${TABLE}.responseBytes AS FLOAT64)
        {% endif %}
      {% endif %};;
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
    drill_fields: [pop_egress_drill*]
    value_format_name: dynamic_thousands_2
    link: {
      label: "PoP Comparison: Current vs Previous Event Egress by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.total_data_egress_current\":\"#1A73E8\",\"object_events.total_data_egress_previous\":\"#9FA8DA\"},\"y_axes\":[{\"label\":\"Total Data Egress (' | append: size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"object_events.total_data_egress_current\",\"id\":\"object_events.total_data_egress_current\",\"name\":\"Current Period\"},{\"axisId\":\"object_events.total_data_egress_previous\",\"id\":\"object_events.total_data_egress_previous\",\"name\":\"Previous Period\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_pop_egress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_data_egress_current+desc&limit=15"
    }
    description: "The total volume of data transferred out of Google Cloud Storage (GCS) specifically within the selected analysis period. The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: total_data_egress_pop_change {
    group_label: "Period-over-Period"
    label: "Total data egress (PoP change)"
    type: number
    sql:
      {% if analysis_date_filter._is_filtered %}
        SAFE_DIVIDE(
          (${total_data_egress_current} - ${total_data_egress_previous}),
          ${total_data_egress_previous}
        )
      {% else %}
        0
      {% endif %} ;;
    value_format_name: percent_2
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if analysis_date_filter._is_filtered %}
        {% if value > 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FEF7E0;color:#9A5B00;">+{{ rendered_value }}</span>
        {% elsif value < 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#E6F4EA;color:#137333;">{{ rendered_value }}</span>
        {% else %}
          <span style="color:#5F6368;">{{ rendered_value }}</span>
        {% endif %}
      {% else %}
        <div style="display: none;"></div>
      {% endif %} 
      </a>
    ;;
    drill_fields: [pop_egress_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous Event Egress by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.total_data_egress_current\":\"#1A73E8\",\"object_events.total_data_egress_previous\":\"#9FA8DA\"},\"y_axes\":[{\"label\":\"Total Data Egress (' | append: size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"object_events.total_data_egress_current\",\"id\":\"object_events.total_data_egress_current\",\"name\":\"Current Period\"},{\"axisId\":\"object_events.total_data_egress_previous\",\"id\":\"object_events.total_data_egress_previous\",\"name\":\"Previous Period\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_pop_egress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_data_egress_current+desc&limit=15"
    }
    description: "The percentage change in data egress volume compared to the previous period. A positive value indicates that more data is being transferred out of GCS than in the prior timeframe."
  }

  measure: total_data_egress_previous {
    group_label: "Period-over-Period"
    label: "Total data egress (previous period)"
    type: sum
    value_format_name: dynamic_thousands_2
    sql:
    {% if analysis_date_filter._is_filtered %}
      CASE WHEN
        ${request_completion_raw} >=
          TIMESTAMP_SUB(CAST({% date_start analysis_date_filter %} AS TIMESTAMP),
          INTERVAL TIMESTAMP_DIFF(CAST({% date_end analysis_date_filter %} AS TIMESTAMP), CAST({% date_start analysis_date_filter %} AS TIMESTAMP), SECOND) SECOND)
        AND
        ${request_completion_raw} < CAST({% date_start analysis_date_filter %} AS TIMESTAMP)
      THEN
        {% if size_unit._parameter_value == "PiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 5))
        {% elsif size_unit._parameter_value == "TiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 4))
        {% elsif size_unit._parameter_value == "GiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 3))
        {% elsif size_unit._parameter_value == "MiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 2))
        {% elsif size_unit._parameter_value == "KiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (1024)
        {% else %}
          CAST(${TABLE}.responseBytes AS FLOAT64)
        {% endif %}
      ELSE 0
      END
    {% else %}
      NULL
    {% endif %} ;;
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
    drill_fields: [pop_egress_drill*]
    description: "The total volume of data transferred out of Google Cloud Storage (GCS) during the timeframe immediately preceding the selected analysis period. This serves as the historical baseline for comparing current data egress trends. The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: total_data_ingress_current {
    group_label: "Period-over-Period"
    label: "Total data ingress (current period)"
    type: sum
    value_format_name: dynamic_thousands_2
    sql:
    {% if analysis_date_filter._is_filtered %}
      CASE WHEN
        {% condition analysis_date_filter %} ${request_completion_raw} {% endcondition %}
      THEN
        {% if size_unit._parameter_value == "PiB" %}
          CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 5))
        {% elsif size_unit._parameter_value == "TiB" %}
          CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 4))
        {% elsif size_unit._parameter_value == "GiB" %}
          CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 3))
        {% elsif size_unit._parameter_value == "MiB" %}
          CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 2))
        {% elsif size_unit._parameter_value == "KiB" %}
          CAST(${TABLE}.requestBytes AS FLOAT64) / (1024)
        {% else %}
          CAST(${TABLE}.requestBytes AS FLOAT64)
        {% endif %}
      ELSE 0
      END
    {% else %}
      {% if size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif size_unit._parameter_value == "MiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 2))
      {% elsif size_unit._parameter_value == "KiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (1024)
      {% else %}
        CAST(${TABLE}.requestBytes AS FLOAT64)
      {% endif %}
    {% endif %} ;;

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
    drill_fields: [pop_ingress_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous Event Ingress by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.total_data_ingress_current\":\"#7CB342\",\"object_events.total_data_ingress_previous\":\"#9FA8DA\"},\"y_axes\":[{\"label\":\"Total Data Ingress (' | append: size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"object_events.total_data_ingress_current\",\"id\":\"object_events.total_data_ingress_current\",\"name\":\"Current Period\"},{\"axisId\":\"object_events.total_data_ingress_previous\",\"id\":\"object_events.total_data_ingress_previous\",\"name\":\"Previous Period\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_pop_ingress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_data_ingress_current+desc&limit=15"
    }
    description: "The total volume of data uploaded or transferred into Google Cloud Storage (GCS) specifically within the selected analysis period. The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: total_data_ingress_pop_change {
    group_label: "Period-over-Period"
    label: "Total data ingress (PoP change)"
    type: number
    sql:
          {% if analysis_date_filter._is_filtered %}
            SAFE_DIVIDE(
              (${total_data_ingress_current} - ${total_data_ingress_previous}),
              ${total_data_ingress_previous}
            )
          {% else %}
            0
          {% endif %} ;;
    value_format_name: percent_2
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if analysis_date_filter._is_filtered %}
        {% if value > 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#E8F0FE;color:#1967D2;">+{{ rendered_value }}</span>
        {% elsif value < 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#F1F3F4;color:#5F6368;">{{ rendered_value }}</span>
        {% else %}
          <span style="color:#5F6368;">{{ rendered_value }}</span>
        {% endif %}
      {% else %}
        <div style="display: none;"></div>
      {% endif %} 
      </a>
    ;;
    drill_fields: [pop_ingress_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous Event Ingress by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.total_data_ingress_current\":\"#7CB342\",\"object_events.total_data_ingress_previous\":\"#9FA8DA\"},\"y_axes\":[{\"label\":\"Total Data Ingress (' | append: size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"object_events.total_data_ingress_current\",\"id\":\"object_events.total_data_ingress_current\",\"name\":\"Current Period\"},{\"axisId\":\"object_events.total_data_ingress_previous\",\"id\":\"object_events.total_data_ingress_previous\",\"name\":\"Previous Period\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_pop_ingress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_data_ingress_current+desc&limit=15"
    }
    description: "The percentage change in data ingress volume compared to the previous period. A positive value indicates that more data is being uploaded or transferred into GCS than in the prior timeframe."
  }

  measure: total_data_ingress_previous {
    group_label: "Period-over-Period"
    label: "Total data ingress (previous period)"
    type: sum
    value_format_name: dynamic_thousands_2
    sql:
        {% if analysis_date_filter._is_filtered %}
          CASE WHEN
            ${request_completion_raw} >=
              TIMESTAMP_SUB(CAST({% date_start analysis_date_filter %} AS TIMESTAMP),
              INTERVAL TIMESTAMP_DIFF(CAST({% date_end analysis_date_filter %} AS TIMESTAMP), CAST({% date_start analysis_date_filter %} AS TIMESTAMP), SECOND) SECOND)
            AND
            ${request_completion_raw} < CAST({% date_start analysis_date_filter %} AS TIMESTAMP)
          THEN
            {% if size_unit._parameter_value == "PiB" %}
              CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 5))
            {% elsif size_unit._parameter_value == "TiB" %}
              CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 4))
            {% elsif size_unit._parameter_value == "GiB" %}
              CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 3))
            {% elsif size_unit._parameter_value == "MiB" %}
              CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 2))
            {% elsif size_unit._parameter_value == "KiB" %}
              CAST(${TABLE}.requestBytes AS FLOAT64) / (1024)
            {% else %}
              CAST(${TABLE}.requestBytes AS FLOAT64)
            {% endif %}
          ELSE 0
          END
        {% else %}
          NULL
        {% endif %} ;;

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
    drill_fields: [pop_ingress_drill*]
    description: "The total volume of data uploaded or transferred into Google Cloud Storage (GCS) during the timeframe immediately preceding the selected analysis period. This serves as the historical baseline for comparing current data ingress trends. The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: total_errors_current {
    group_label: "Period-over-Period"
    label: "Total errors (current period)"
    type: sum
    sql:
    CASE
      WHEN {% condition analysis_date_filter %} ${request_completion_raw} {% endcondition %}
      AND ${response_status} >= 400
      THEN 1
      ELSE 0
    END ;;
    drill_fields: [pop_errors_drill*]
    value_format_name: dynamic_thousands
    link: {
      label: "PoP Comparison: Current vs Previous Total Errors by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.total_errors_current\":\"#EA4335\",\"object_events.total_errors_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_errors_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_errors_current+desc&limit=15"
    }
    description: "The total number of failed requests (HTTP 400+) specifically within the selected analysis period."
  }

  measure: total_errors_pop_change {
    group_label: "Period-over-Period"
    label: "Total errors (PoP change)"
    type: number
    sql:
    {% if analysis_date_filter._is_filtered %}
      SAFE_DIVIDE(
        (${total_errors_current} - ${total_errors_previous}),
        ${total_errors_previous}
      )
    {% else %}
      0
    {% endif %} ;;
    value_format_name: percent_2
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if analysis_date_filter._is_filtered %}
        {% if value > 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FCE8E6;color:#C5221F;">+{{ rendered_value }}</span>
        {% elsif value < 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#E6F4EA;color:#137333;">{{ rendered_value }}</span>
        {% else %}
          <span style="color:#5F6368;">{{ rendered_value }}</span>
        {% endif %}
      {% else %}
        <div style="display: none;"></div>
      {% endif %} 
      </a>
    ;;
    drill_fields: [pop_errors_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous Total Errors by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.total_errors_current\":\"#EA4335\",\"object_events.total_errors_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_errors_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_errors_current+desc&limit=15"
    }
    description: "The percentage change in total errors compared to the previous period."
  }

  measure: total_errors_previous {
    group_label: "Period-over-Period"
    label: "Total errors (previous period)"
    type: sum
    sql:
      {% if analysis_date_filter._is_filtered %}
    CASE
      WHEN ${request_completion_raw} >=
           TIMESTAMP_SUB(CAST({% date_start analysis_date_filter %} AS TIMESTAMP),
           INTERVAL TIMESTAMP_DIFF(CAST({% date_end analysis_date_filter %} AS TIMESTAMP), CAST({% date_start analysis_date_filter %} AS TIMESTAMP), SECOND) SECOND)
      AND ${request_completion_raw} < CAST({% date_start analysis_date_filter %} AS TIMESTAMP)
      AND ${response_status} >= 400
      THEN 1
      ELSE 0
    END
      {% else %}
        NULL
      {% endif %} ;;
    drill_fields: [pop_errors_drill*]
    value_format_name: dynamic_thousands
    description: "The total number of failed requests (HTTP 400+) during the timeframe immediately preceding the selected analysis period."
  }

  measure: total_requests_current {
    group_label: "Period-over-Period"
    label: "Total requests (current period)"
    type: count_distinct
    sql:
      {% if analysis_date_filter._is_filtered %}
        CASE
          WHEN {% condition analysis_date_filter %} ${request_completion_raw} {% endcondition %}
          THEN ${request_id}
        END
      {% else %}
        ${request_id}
      {% endif %};;
    drill_fields: [pop_requests_drill*]
    value_format_name: dynamic_thousands
    link: {
      label: "PoP Comparison: Current vs Previous Total Requests by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.total_requests_current\":\"#1A73E8\",\"object_events.total_requests_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_requests_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_requests_current+desc&limit=15"
    }
    description: "The total number of unique operations processed by Google Cloud Storage specifically within the selected analysis period. This uses a distinct count of Request IDs to ensure accurate traffic volume reporting."
  }

  measure: total_requests_pop_change {
    group_label: "Period-over-Period"
    label: "Total requests (PoP change)"
    type: number
    sql:
      {% if analysis_date_filter._is_filtered %}
        SAFE_DIVIDE(
          (${total_requests_current} - ${total_requests_previous}),
          ${total_requests_previous}
        )
      {% else %}
        0
      {% endif %};;
    value_format_name: percent_2
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if analysis_date_filter._is_filtered %}
        {% if value > 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#E8F0FE;color:#1967D2;">+{{ rendered_value }}</span>
        {% elsif value < 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#F1F3F4;color:#5F6368;">{{ rendered_value }}</span>
        {% else %}
          <span style="color:#5F6368;">{{ rendered_value }}</span>
        {% endif %}
      {% else %}
        <div style="display: none;"></div>
      {% endif %} 
      </a>
    ;;
    drill_fields: [pop_requests_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous Total Requests by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.total_requests_current\":\"#1A73E8\",\"object_events.total_requests_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_requests_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_requests_current+desc&limit=15"
    }
    description: "The percentage change in the total volume of requests compared to the previous period. A positive value indicates an overall increase in traffic to the monitored resources relative to the prior timeframe."
  }

  measure: total_requests_previous {
    group_label: "Period-over-Period"
    label: "Total requests (previous period)"
    type: count_distinct
    sql:
      {% if analysis_date_filter._is_filtered %}
        CASE
          WHEN ${request_completion_raw} >=
            TIMESTAMP_SUB(CAST({% date_start analysis_date_filter %} AS TIMESTAMP),
            INTERVAL TIMESTAMP_DIFF(CAST({% date_end analysis_date_filter %} AS TIMESTAMP), CAST({% date_start analysis_date_filter %} AS TIMESTAMP), SECOND) SECOND)
          AND
            ${request_completion_raw} < CAST({% date_start analysis_date_filter %} AS TIMESTAMP)
          THEN ${request_id}
        END
      {% else %}
        NULL
      {% endif %};;
    drill_fields: [pop_requests_drill*]
    value_format_name: dynamic_thousands
    description: "The total number of unique operations processed by Google Cloud Storage specifically during the timeframe immediately preceding the selected analysis period. This uses a distinct count of Request IDs to ensure accurate traffic volume reporting."
  }

  measure: total_server_errors_current {
    group_label: "Period-over-Period"
    label: "Total server errors (current period)"
    type: sum
    sql:
      CASE
        WHEN {% condition analysis_date_filter %} ${request_completion_raw} {% endcondition %}
        AND ${response_status} >= 500
        THEN 1
        ELSE 0
      END ;;
    drill_fields: [pop_server_errors_drill*]
    value_format_name: dynamic_thousands
    link: {
      label: "PoP Comparison: Current vs Previous Server Errors (5xx) by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.total_server_errors_current\":\"#EA4335\",\"object_events.total_server_errors_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_server_errors_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_server_errors_current+desc&limit=15"
    }
    description: "The total number of server-side failed requests (HTTP 500+) specifically within the selected analysis period."
  }

  measure: total_server_errors_pop_change {
    group_label: "Period-over-Period"
    label: "Total server errors (PoP change)"
    type: number
    sql:
      {% if analysis_date_filter._is_filtered %}
        SAFE_DIVIDE(
          (${total_server_errors_current} - ${total_server_errors_previous}),
          ${total_server_errors_previous}
        )
      {% else %}
        0
      {% endif %} ;;
    value_format_name: percent_2
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if analysis_date_filter._is_filtered %}
        {% if value > 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FCE8E6;color:#C5221F;">+{{ rendered_value }}</span>
        {% elsif value < 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#E6F4EA;color:#137333;">{{ rendered_value }}</span>
        {% else %}
          <span style="color:#5F6368;">{{ rendered_value }}</span>
        {% endif %}
      {% else %}
        <div style="display: none;"></div>
      {% endif %} 
      </a>
    ;;
    drill_fields: [pop_server_errors_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous Server Errors (5xx) by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.total_server_errors_current\":\"#EA4335\",\"object_events.total_server_errors_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_server_errors_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_server_errors_current+desc&limit=15"
    }
    description: "The percentage change in server errors (5xx) compared to the previous period."
  }

  measure: total_server_errors_previous {
    group_label: "Period-over-Period"
    label: "Total server errors (previous period)"
    type: sum
    sql:
      {% if analysis_date_filter._is_filtered %}
      CASE
        WHEN ${request_completion_raw} >=
             TIMESTAMP_SUB(CAST({% date_start analysis_date_filter %} AS TIMESTAMP),
             INTERVAL TIMESTAMP_DIFF(CAST({% date_end analysis_date_filter %} AS TIMESTAMP), CAST({% date_start analysis_date_filter %} AS TIMESTAMP), SECOND) SECOND)
        AND ${request_completion_raw} < CAST({% date_start analysis_date_filter %} AS TIMESTAMP)
        AND ${response_status} >= 500
        THEN 1
        ELSE 0
      END
      {% else %}
        NULL
      {% endif %} ;;
    drill_fields: [pop_server_errors_drill*]
    value_format_name: dynamic_thousands
    description: "The total number of server-side failed requests (HTTP 500+) during the timeframe immediately preceding the selected analysis period."
  }

  measure: total_success_requests_current {
    group_label: "Period-over-Period"
    label: "Total success requests (current period)"
    type: sum
    sql:
      CASE
        WHEN {% condition analysis_date_filter %} ${request_completion_raw} {% endcondition %}
        AND ${response_status} >= 200 AND ${response_status} < 300
        THEN 1
        ELSE 0
      END;;
    drill_fields: [pop_success_requests_drill*]
    value_format_name: dynamic_thousands
    link: {
      label: "PoP Comparison: Current vs Previous Success Requests (2xx) by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.total_success_requests_current\":\"#7CB342\",\"object_events.total_success_requests_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_success_requests_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_success_requests_current+desc&limit=15"
    }
    description: "The total number of successful requests (HTTP 200-299) specifically within the selected analysis period."
  }

  measure: total_success_requests_pop_change {
    group_label: "Period-over-Period"
    label: "Total success requests (PoP change)"
    type: number
    sql:
      {% if analysis_date_filter._is_filtered %}
        SAFE_DIVIDE(
          (${total_success_requests_current} - ${total_success_requests_previous}),
          ${total_success_requests_previous}
        )
      {% else %}
        0
      {% endif %};;
    value_format_name: percent_2
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if analysis_date_filter._is_filtered %}
        {% if value > 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#E6F4EA;color:#137333;">+{{ rendered_value }}</span>
        {% elsif value < 0 %}
          <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FEF7E0;color:#9A5B00;">{{ rendered_value }}</span>
        {% else %}
          <span style="color:#5F6368;">{{ rendered_value }}</span>
        {% endif %}
      {% else %}
        <div style="display: none;"></div>
      {% endif %} 
      </a>
    ;;
    drill_fields: [pop_success_requests_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous Success Requests (2xx) by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"object_events.total_success_requests_current\":\"#7CB342\",\"object_events.total_success_requests_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_success_requests_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_events.total_success_requests_current+desc&limit=15"
    }
    description: "The percentage change in successful requests compared to the previous period."
  }

  measure: total_success_requests_previous {
    group_label: "Period-over-Period"
    label: "Total success requests (previous period)"
    type: sum
    sql:
      {% if analysis_date_filter._is_filtered %}
      CASE
        WHEN ${request_completion_raw} >=
          TIMESTAMP_SUB(CAST({% date_start analysis_date_filter %} AS TIMESTAMP),
          INTERVAL TIMESTAMP_DIFF(CAST({% date_end analysis_date_filter %} AS TIMESTAMP), CAST({% date_start analysis_date_filter %} AS TIMESTAMP), SECOND) SECOND)
        AND
          ${request_completion_raw} < CAST({% date_start analysis_date_filter %} AS TIMESTAMP)
        AND ${response_status} >= 200 AND ${response_status} < 300
        THEN 1
        ELSE 0
      END
      {% else %}
        NULL
      {% endif %} ;;
    drill_fields: [pop_success_requests_drill*]
    value_format_name: dynamic_thousands
    description: "The total number of successful requests (HTTP 200-299) during the timeframe immediately preceding the selected analysis period."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Aid Period over Period (PoP) Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  # --------------------------------------------------------------------------------------------------------
  # ------------------------------- Filters  -------------------------------------
  # --------------------------------------------------------------------------------------------------------

  filter: analysis_date_filter {
    group_label: "Period-over-Period"
    type: date
    label: "Snapshot start range"
    description: "Select the date range for analysis. The 'Previous Period' measure will automatically calculate based on this duration."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Parameters -------------------------------
  # --------------------------------------------------------------------------------------------------------

  parameter: aggregate_function {
    hidden: yes
    label: "Selected metric"
    type: unquoted

    allowed_value: {
      label: "Total requests"
      value: "total_requests"
    }

    allowed_value: {
      label: "Total POST requests"
      value: "total_post_requests"
    }

    allowed_value: {
      label: "Total PUT requests"
      value: "total_put_requests"
    }

    allowed_value: {
      label: "Total PATCH requests"
      value: "total_patch_requests"
    }

    allowed_value: {
      label: "Total DELETE requests"
      value: "total_delete_requests"
    }

    allowed_value: {
      label: "95th percentile - request time"
      value: "ninety_five_percentile_request_time"
    }

    allowed_value: {
      label: "Total success requests"
      value: "total_success_requests"
    }

    allowed_value: {
      label: "Total errors"
      value: "total_errors"
    }

    allowed_value: {
      label: "Total client errors"
      value: "total_client_errors"
    }

    allowed_value: {
      label: "Total server errors"
      value: "total_server_errors"
    }

    default_value: "total_requests"
    description: "This parameter allows users to specify the desired measure for the selected measure metric. The default value, 'Total Requests', displays the Total Request metric."
  }

  parameter: bucket_project_selector {
    hidden: yes
    label: "Bucket or project selector"
    type: unquoted

    allowed_value: {
      label: "Bucket"
      value: "bucket"
    }

    allowed_value: {
      label: "Project Name"
      value: "project_name"
    }

    default_value: "bucket"
    description: "This parameter allows users to specify the desired dimension for the selected Bucket or Project Name. The default value, 'Bucket', displays the Bucket name."
  }

  parameter: date_granularity {
    hidden: yes
    type: unquoted
    label: "Date granularity"
    description: "This parameter allows users to specify the desired Request Completion Timestamp granularity. The default measure for this parameter is Date and Hour."

    allowed_value: {
      label: "Date and hour"
      value: "date_hour"
    }

    allowed_value: {
      label: "Date"
      value: "date"
    }

    allowed_value: {
      label: "Year month"
      value: "year_month"
    }

    allowed_value: {
      label: "Month name"
      value: "month_name"
    }

    default_value: "date_hour"
  }

  parameter: dimension_selector {
    hidden: yes
    label: "Dimension selector"
    type: unquoted

    allowed_value: {
      label: "HTTP method"
      value: "http_method"
    }

    allowed_value: {
      label: "Status"
      value: "status"
    }

    allowed_value: {
      label: "Request host"
      value: "request_host"
    }

    allowed_value: {
      label: "Request operation"
      value: "request_operation"
    }

    allowed_value: {
      label: "Location"
      value: "location"
    }

    allowed_value: {
      label: "Storage class"
      value: "storage_class"
    }

    default_value: "http_method"
    description: "This parameter allows users to specify the desired dimension. The default value: 'HTTP Method."
  }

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

  parameter: size_unit {
    type: unquoted
    label: "Size unit"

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

  measure: drill_429_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_too_many_requests_errors]
    description: "Drill helper for Top-N buckets by 429 throttled object events (1 dim + 1 measure)."
  }

  measure: drill_429_by_error_reason {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [error_reason, total_too_many_requests_errors]
    description: "Drill helper for non-NULL 429 error reasons breakdown."
  }

  measure: drill_429_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, total_too_many_requests_errors]
    description: "Drill helper for daily 429 throttled object event trend."
  }

  measure: drill_client_errors_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_client_errors]
    description: "Drill helper for Top-N buckets by client errors (1 dim + 1 measure)."
  }

  measure: drill_client_errors_by_op {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_operation, total_client_errors]
    description: "Drill helper for client errors by operation (1 dim + 1 measure)."
  }

  measure: drill_client_errors_by_status_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, response_status_string, total_client_errors]
    description: "Pivoted drill helper for daily client errors stacked by HTTP status code."
  }

  measure: drill_created_size_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, total_created_storage_size]
    description: "Drill helper for daily created object storage size trend."
  }

  measure: drill_delete_requests_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, total_delete_requests]
    description: "Drill helper for daily DELETE object request trend."
  }

  measure: drill_deleted_size_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, total_deleted_storage_size]
    description: "Drill helper for daily deleted object storage size trend."
  }

  measure: drill_egress_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_data_egress]
    description: "Drill helper for Top-N buckets by object event egress (1 dim + 1 measure)."
  }

  measure: drill_egress_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, total_data_egress]
    description: "Drill helper for daily object event egress trend."
  }

  measure: drill_egress_vs_ingress_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, total_data_ingress, total_data_egress]
    description: "Drill helper for daily object event ingress vs egress comparison."
  }

  measure: drill_errors_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_errors]
    description: "Drill helper for Top-N buckets by total object event errors."
  }

  measure: drill_errors_by_status_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, response_status_string, total_errors]
    description: "Pivoted drill helper for daily object event errors stacked by HTTP status code."
  }

  measure: drill_latency_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_requests, average_latency_ms, ninety_five_percentile_request_time, total_data_ingress, total_errors]
    description: "Ranked table drill helper comparing Avg vs P95 latency (ms) alongside request volume, ingress payload, and error count so low-volume noise buckets are transparent."
  }

  measure: drill_latency_by_operation {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_operation, average_latency_ms, ninety_five_percentile_request_time]
    description: "Drill helper for Avg vs P95 latency (ms) by GCS request operation."
  }

  measure: drill_latency_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, average_latency_ms, ninety_five_percentile_request_time]
    description: "Drill helper for daily Avg vs P95 request latency trend."
  }

  measure: drill_latest_events {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [event_row_detail*]
    description: "Cost-safe drill helper for latest 100 individual object events."
  }

  measure: drill_patch_requests_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, total_patch_requests]
    description: "Drill helper for daily PATCH object request trend."
  }

  measure: drill_pop_avg_latency_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, average_latency_ms_current, average_latency_ms_previous]
    description: "PoP drill helper comparing current vs previous Avg Latency (ms) across top buckets."
  }

  measure: drill_pop_client_errors_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_client_errors_current, total_client_errors_previous]
    description: "PoP drill helper comparing current vs previous Client Errors (4xx) across top buckets."
  }

  measure: drill_pop_egress_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_data_egress_current, total_data_egress_previous]
    description: "PoP drill helper comparing current vs previous Event Egress across top buckets."
  }

  measure: drill_pop_errors_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_errors_current, total_errors_previous]
    description: "PoP drill helper comparing current vs previous Total Errors across top buckets."
  }

  measure: drill_pop_ingress_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_data_ingress_current, total_data_ingress_previous]
    description: "PoP drill helper comparing current vs previous Event Ingress across top buckets."
  }

  measure: drill_pop_p95_latency_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, ninety_five_percentile_request_time_current, ninety_five_percentile_request_time_previous]
    description: "PoP drill helper comparing current vs previous P95 Latency (ms) across top buckets."
  }

  measure: drill_pop_requests_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_requests_current, total_requests_previous]
    description: "PoP drill helper comparing current vs previous Total Requests across top buckets."
  }

  measure: drill_pop_server_errors_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_server_errors_current, total_server_errors_previous]
    description: "PoP drill helper comparing current vs previous Server Errors (5xx) across top buckets."
  }

  measure: drill_pop_success_requests_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_success_requests_current, total_success_requests_previous]
    description: "PoP drill helper comparing current vs previous Success Requests (2xx) across top buckets."
  }

  measure: drill_post_requests_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, total_post_requests]
    description: "Drill helper for daily POST object request trend."
  }

  measure: drill_put_requests_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, total_put_requests]
    description: "Drill helper for daily PUT object request trend."
  }

  measure: drill_requests_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_requests]
    description: "Drill helper for Top-N buckets by object event requests (1 dim + 1 measure)."
  }

  measure: drill_requests_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, total_requests]
    description: "Drill helper for daily object event request trend."
  }

  measure: drill_selected_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, selected_measure]
    description: "Parameter-aware drill helper for Top-N buckets by selected event metric."
  }

  measure: drill_selected_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, selected_measure]
    description: "Parameter-aware drill helper for daily selected event metric trend."
  }

  measure: drill_server_errors_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_server_errors]
    description: "Drill helper for Top-N buckets by HTTP 5xx server errors (1 dim + 1 measure)."
  }

  measure: drill_server_errors_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, total_server_errors]
    description: "Drill helper for daily HTTP 5xx server error trend."
  }

  measure: drill_slowest_events {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [slowest_events_detail*]
    description: "Cost-safe drill helper for Top 100 slowest individual object events including object size right next to processing latency."
  }

  measure: drill_success_requests_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_completion_date, total_success_requests]
    description: "Drill helper for daily HTTP 2xx successful object event trend."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Sets (Drill Fields) ------------------------
  # --------------------------------------------------------------------------------------------------------

  set: client_error_drill {
    fields: [
      bucket_name,
      request_operation,
      response_status,
      error_reason,
      total_client_errors
    ]
  }

  set: detail {
    fields: [
      bucket_name,
      request_operation,
      total_requests,
      total_errors,
      average_latency_ms
    ]
  }

  set: egress_drill {
    fields: [
      bucket_name,
      storage_class,
      request_operation,
      total_data_egress,
      total_data_ingress
    ]
  }

  set: error_drill {
    fields: [
      bucket_name,
      request_operation,
      response_status,
      total_errors,
      total_client_errors,
      total_server_errors
    ]
  }

  set: event_row_detail {
    fields: [
      request_completion_time,
      bucket_name,
      object_name,
      request_operation,
      response_status,
      error_reason,
      request_processing_time
    ]
  }

  set: http_method_drill {
    fields: [
      bucket_name,
      request_http_method,
      request_operation,
      total_requests,
      total_errors
    ]
  }

  set: latency_drill {
    fields: [
      bucket_name,
      request_operation,
      average_latency_ms,
      ninety_five_percentile_request_time,
      total_requests
    ]
  }

  set: server_error_drill {
    fields: [
      bucket_name,
      request_operation,
      response_status,
      total_server_errors,
      average_latency_ms
    ]
  }

  set: slowest_events_detail {
    fields: [
      request_completion_time,
      bucket_name,
      object_name,
      request_operation,
      size,
      response_status,
      request_processing_time
    ]
  }

  set: storage_drill {
    fields: [
      bucket_name,
      storage_class,
      request_operation,
      total_created_storage_size,
      total_deleted_storage_size,
      total_storage_size
    ]
  }

  set: success_drill {
    fields: [
      bucket_name,
      request_operation,
      response_status,
      total_success_requests,
      average_latency_ms
    ]
  }

  set: throughput_drill {
    fields: [
      bucket_name,
      storage_class,
      request_operation,
      total_data_ingress,
      total_data_egress
    ]
  }

  set: pop_avg_latency_drill {
    fields: [
      bucket_name,
      request_operation,
      average_latency_ms_current,
      average_latency_ms_previous,
      average_latency_ms_pop_change
    ]
  }

  set: pop_p95_latency_drill {
    fields: [
      bucket_name,
      request_operation,
      ninety_five_percentile_request_time_current,
      ninety_five_percentile_request_time_previous,
      ninety_five_percentile_request_time_pop_change
    ]
  }

  set: pop_client_errors_drill {
    fields: [
      bucket_name,
      request_operation,
      total_client_errors_current,
      total_client_errors_previous,
      total_client_errors_pop_change
    ]
  }

  set: pop_egress_drill {
    fields: [
      bucket_name,
      request_operation,
      total_data_egress_current,
      total_data_egress_previous,
      total_data_egress_pop_change
    ]
  }

  set: pop_ingress_drill {
    fields: [
      bucket_name,
      request_operation,
      total_data_ingress_current,
      total_data_ingress_previous,
      total_data_ingress_pop_change
    ]
  }

  set: pop_errors_drill {
    fields: [
      bucket_name,
      request_operation,
      total_errors_current,
      total_errors_previous,
      total_errors_pop_change
    ]
  }

  set: pop_requests_drill {
    fields: [
      bucket_name,
      request_operation,
      total_requests_current,
      total_requests_previous,
      total_requests_pop_change
    ]
  }

  set: pop_server_errors_drill {
    fields: [
      bucket_name,
      request_operation,
      total_server_errors_current,
      total_server_errors_previous,
      total_server_errors_pop_change
    ]
  }

  set: pop_success_requests_drill {
    fields: [
      bucket_name,
      request_operation,
      total_success_requests_current,
      total_success_requests_previous,
      total_success_requests_pop_change
    ]
  }

  drill_fields: [detail*]
}
