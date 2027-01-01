# -------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Feb 12, 2026
# Modified Date: Dec 9, 2026
# Purpose: Contains information about the Bucket Region Activity View Table inside the Storage Intelligence linked Dataset.
# --------------------------------------------------------------------------
view: bucket_region_activity {

  sql_table_name: `@{PROJECT_ID}.@{BIGQUERY_DATASET}.bucket_region_activity_view` ;;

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
        COALESCE(CAST(${TABLE}.snapshotStartTime AS STRING), ''), '_',
        COALESCE(CAST(${TABLE}.snapshotEndTime AS STRING), ''), '_',
        COALESCE(${TABLE}.name, ''), '_',
        COALESCE(${TABLE}.bucketLocation, ''), '_',
        COALESCE(${TABLE}.requestLocation, ''), '-',
        COALESCE(CAST(${TABLE}.project AS STRING), '')
      );;
    description: "A composite primary key that uniquely identifies each row by concatenating the snapshot window, bucket name, locations, and project ID. This ensures unique identification for every bucket-region-activity combination."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: bucket_location {
    label: "Bucket location"
    type: string
    sql: ${TABLE}.bucketLocation ;;
    drill_fields: [request_location, bucket_name]
    description: "The region where the API calls were executed and processed. Use this dimension to analyze traffic patterns, specifically to track data volume sent (egress) from and injected (ingress) into this location."
  }

  dimension: bucket_name {
    label: "Bucket name"
    type: string
    sql: ${TABLE}.name ;;
    drill_fields: [request_location]
    link: {
      label: "Open Bucket in Google Cloud Console"
      url: "https://console.cloud.google.com/storage/browser/{{ value | encode_uri }}{% if project_attributes.project_id._is_selected and project_attributes.project_id._value != blank %}?project={{ project_attributes.project_id._value | url_encode }}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    link: {
      label: "Explore Bucket Activity & 429 Errors"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_activity?fields=bucket_activity.snapshot_start_date,bucket_activity.bucket_name,bucket_activity.total_requests,bucket_activity.total_429_error_responses,bucket_activity.error_rate,bucket_activity.total_data_egress&f[bucket_activity.bucket_name]={{ value | url_encode }}&sorts=bucket_activity.snapshot_start_date+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Explore Bucket Configuration & Security"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_attributes?fields=bucket_attributes.bucket_name,bucket_attributes.location,bucket_attributes.storage_class,bucket_attributes.public_access_prevention,bucket_attributes.uniform_bucket_level_access_status,bucket_attributes.bucket_default_encryption,bucket_attributes.total_storage_size&f[bucket_attributes.bucket_name]={{ value | url_encode }}&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Explore Recent Write/Delete Object Events"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.request_host,object_events.response_status,object_events.request_processing_time&f[object_events.bucket_name]={{ value | url_encode }}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The unique name of the Google Cloud Storage bucket."
  }

  dimension: generation {
    label: "Generation"
    type: number
    sql: ${TABLE}.generation ;;
    value_format: "0"
    description: "The unique identifier for this specific instance of the bucket. If a bucket is deleted and recreated with the same name, it receives a new generation number, allowing you to distinguish between the old and new instances."
  }

  dimension: is_cross_region {
    label: "Is cross-region or outside GCP"
    type: yesno
    sql: UPPER(${TABLE}.bucketLocation) != UPPER(${TABLE}.requestLocation) ;;
    description: "Yes when the request destination/origin location differs from the bucket's physical storage location (cross-region or Outside GCP traffic); No for same-region traffic."
  }

  dimension: project {
    label: "Project number"
    type: string
    sql: CAST(${TABLE}.project AS STRING) ;;
    drill_fields: [bucket_name, bucket_location]
    description: "The unique numeric identifier for the Google Cloud Project (e.g., 123456789012)."
  }

  dimension: request_bytes {
    label: "Ingress data - operation"
    type: number
    value_format: "#,##0.00"
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        ${TABLE}.requestBytes / POW(1024, 5)
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        ${TABLE}.requestBytes / POW(1024, 4)
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        ${TABLE}.requestBytes / POW(1024, 3)
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.requestBytes / POW(1024, 2)
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        ${TABLE}.requestBytes / 1024
      {% else %}
        ${TABLE}.requestBytes
      {% endif %};;
    description: "The volume of data injected (Ingress) into the bucket location during API operations. Visualizations display formatted units (e.g., 'GiB'), while exports use the raw value scaled to the 'Throughput Size Unit' parameter."
    html:
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = throughput_size_unit._parameter_value %}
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
  }

  dimension: request_location {
    label: "Request location"
    type: string
    sql: UPPER(${TABLE}.requestLocation) ;;
    drill_fields: [bucket_location, bucket_name]
    description: "The remote location where the data was sent or transferred. Represents the destination of egress traffic or the origin of the request, distinct from the bucket's physical storage location."
  }

  dimension: response_bytes {
    label: "Data egress - operation"
    type: number
    value_format: "#,##0.00"
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        ${TABLE}.responseBytes / POW(1024, 5)
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        ${TABLE}.responseBytes / POW(1024, 4)
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        ${TABLE}.responseBytes / POW(1024, 3)
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.responseBytes / POW(1024, 2)
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        ${TABLE}.responseBytes / 1024
      {% else %}
        ${TABLE}.responseBytes
      {% endif %};;
    description: "The volume of data sent (Egress) from the bucket to the request location. This represents the payload delivered to the client or service. Visualizations show formatted units (e.g., 'GiB'), while exports use the raw value scaled to the 'Throughput Size Unit' parameter."
    html:
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = throughput_size_unit._parameter_value %}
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
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Aid Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimension Group -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension_group: snapshot_end {
    group_label: "Snapshot end timeframe"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.snapshotEndTime ;;
    description: "The end time of the aggregation interval (exclusive). Traffic volume recorded in this row occurred strictly before this timestamp."
  }

  dimension_group: snapshot_start {
    group_label: "Snapshot start timeframe"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.snapshotStartTime ;;
    description: "The start time of the aggregation interval. Traffic volume (ingress/egress) recorded in this row occurred after this timestamp."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: selected_measure {
    hidden: yes
    label_from_parameter: aggregate_function
    type: number
    value_format_name: dynamic_thousands_2
    sql:
      {% if aggregate_function._parameter_value == "total_data_egress" %}
        ${total_data_egress}
      {% elsif aggregate_function._parameter_value == "total_data_ingress" %}
        ${total_data_ingress}
      {% else %}
        ${total_data_egress}
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = throughput_size_unit._parameter_value %}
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
    drill_fields: [traffic_distribution_drill*]
    link: {
      label: "Bucket-Grouped Regional Traffic Distribution (Table)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_labels\":{\"bucket_region_activity.selected_measure\":\"Total Requested Region\",\"bucket_totals_summary.selected_measure\":\"Total Bucket Origin\"},\"series_cell_visualizations\":{\"bucket_region_activity.selected_measure\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}},\"bucket_region_activity.traffic_percentage\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E0F7FA\",\"#2BB8CA\"]}},\"bucket_totals_summary.selected_measure\":{\"is_active\":false}},\"defaults_version\":1}' %}{{ drill_traffic_distribution._link | replace: '&limit=500', '' }}&f[bucket_region_activity.aggregate_function]={{ aggregate_function._parameter_value | replace: '_', '^_' | url_encode }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_totals_summary.selected_measure+desc,bucket_region_activity.bucket_name+asc,bucket_region_activity.traffic_percentage+desc&limit=100"
    }
    link: {
      label: "Top 15 Buckets by Selected Transfer Metric (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"bucket_region_activity.selected_measure\":\"#1A73E8\"},\"y_axes\":[{\"label\":\"Transfer Volume (' | append: throughput_size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"bucket_region_activity.selected_measure\",\"id\":\"bucket_region_activity.selected_measure\",\"name\":\"Selected Transfer Metric\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_selected_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_region_activity.selected_measure+desc&limit=15"
    }
    link: {
      label: "Daily Selected Transfer Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_region_activity.selected_measure\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_selected_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_region_activity.snapshot_start_date+asc&limit=90"
    }
    description: "Dynamic measure that switches between Ingress and Egress metrics based on the user's selection in the 'Aggregate Function' parameter."
  }

  measure: total_buckets {
    group_label: "Inventory overview"
    label: "Total buckets"
    type: count_distinct
    sql: ${bucket_name} ;;
    drill_fields: [bucket_inventory_drill*]
    description: "The count of unique buckets that had active traffic (ingress or egress) during the selected time period."
    value_format_name: dynamic_thousands
  }

  measure: total_data_egress {
    label: "Total data egress"
    type: sum
    value_format_name: dynamic_thousands_2
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.responseBytes / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        ${TABLE}.responseBytes / (1024)
      {% else %}
        ${TABLE}.responseBytes
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = throughput_size_unit._parameter_value %}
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
    drill_fields: [detail*]
    link: {
      label: "Bucket-Grouped Regional Egress Distribution (Table)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_labels\":{\"bucket_region_activity.selected_measure\":\"Total Requested Region\",\"bucket_totals_summary.selected_measure\":\"Total Bucket Origin\"},\"series_cell_visualizations\":{\"bucket_region_activity.selected_measure\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}},\"bucket_region_activity.traffic_percentage\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E0F7FA\",\"#2BB8CA\"]}},\"bucket_totals_summary.selected_measure\":{\"is_active\":false}},\"defaults_version\":1}' %}{{ drill_traffic_distribution._link | replace: '&limit=500', '' }}&f[bucket_region_activity.aggregate_function]=total%5E_data%5E_egress&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_totals_summary.selected_measure+desc,bucket_region_activity.bucket_name+asc,bucket_region_activity.traffic_percentage+desc&limit=100"
    }
    link: {
      label: "Top 15 Egress Prefixes in Bucket Activity"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_activity?fields=bucket_activity.bucket_name,bucket_activity__top_prefixes_response_bytes.prefix,bucket_activity__top_prefixes_response_bytes.total_egress_data&sorts=bucket_activity__top_prefixes_response_bytes.total_egress_data+desc&limit=15{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[bucket_activity.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_region_activity.bucket_name'] != blank %}&f[bucket_activity.bucket_name]={{ _filters['bucket_region_activity.bucket_name'] | url_encode }}{% endif %}{% if bucket_location._is_selected %}{% if bucket_location._value != blank %}&f[bucket_activity.location]={{ bucket_location._value | url_encode }}{% endif %}{% elsif _filters['bucket_region_activity.bucket_location'] != blank %}&f[bucket_activity.location]={{ _filters['bucket_region_activity.bucket_location'] | url_encode }}{% endif %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% if snapshot_start_date._is_selected %}{% if snapshot_start_date._value != blank %}&f[bucket_activity.snapshot_start_date]={{ snapshot_start_date._value | url_encode }}{% endif %}{% elsif _filters['bucket_region_activity.snapshot_start_date'] != blank %}&f[bucket_activity.snapshot_start_date]={{ _filters['bucket_region_activity.snapshot_start_date'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Top 20 Cross-Region & Outside-GCP Egress Corridors (Ranked Table)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_cell_visualizations\":{\"bucket_region_activity.total_buckets\":{\"is_active\":false},\"bucket_region_activity.total_data_egress\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}}},\"defaults_version\":1}' %}{{ drill_egress_by_region_pair._link | replace: '&limit=500', '' }}{% if request_location._in_query %}&f[bucket_region_activity.request_location]={% endif %}&f[bucket_region_activity.is_cross_region]=Yes&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_region_activity.total_data_egress+desc&limit=20"
    }
    link: {
      label: "Top 15 Cross-Region Egress Buckets (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"bucket_region_activity.total_data_egress\":\"#1A73E8\"},\"y_axes\":[{\"label\":\"Total Data Egress (' | append: throughput_size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"bucket_region_activity.total_data_egress\",\"id\":\"bucket_region_activity.total_data_egress\",\"name\":\"Total Data Egress\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_egress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_region_activity.total_data_egress+desc&limit=15"
    }
    link: {
      label: "Daily Cross-Region Egress Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_region_activity.total_data_egress\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_egress_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_region_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The total volume of data sent (Egress) from Google Cloud Storage buckets to the request locations. Visualizations display formatted units (e.g., 'GiB'), while exports use the raw value scaled to the 'Throughput Size Unit' parameter."
  }

  measure: total_data_ingress {
    label: "Total data ingress"
    type: sum
    value_format_name: dynamic_thousands_2
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.requestBytes / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        ${TABLE}.requestBytes / (1024)
      {% else %}
        ${TABLE}.requestBytes
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = throughput_size_unit._parameter_value %}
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
    drill_fields: [ingress_drill*]
    link: {
      label: "Bucket-Grouped Regional Ingress Distribution (Table)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_labels\":{\"bucket_region_activity.selected_measure\":\"Total Requested Region\",\"bucket_totals_summary.selected_measure\":\"Total Bucket Origin\"},\"series_cell_visualizations\":{\"bucket_region_activity.selected_measure\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}},\"bucket_region_activity.traffic_percentage\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E0F7FA\",\"#2BB8CA\"]}},\"bucket_totals_summary.selected_measure\":{\"is_active\":false}},\"defaults_version\":1}' %}{{ drill_traffic_distribution._link | replace: '&limit=500', '' }}&f[bucket_region_activity.aggregate_function]=total%5E_data%5E_ingress&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_totals_summary.selected_measure+desc,bucket_region_activity.bucket_name+asc,bucket_region_activity.traffic_percentage+desc&limit=100"
    }
    link: {
      label: "Top 15 Cross-Region Ingress Buckets (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"bucket_region_activity.total_data_ingress\":\"#7CB342\"},\"y_axes\":[{\"label\":\"Total Data Ingress (' | append: throughput_size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"bucket_region_activity.total_data_ingress\",\"id\":\"bucket_region_activity.total_data_ingress\",\"name\":\"Total Data Ingress\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_ingress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_region_activity.total_data_ingress+desc&limit=15"
    }
    link: {
      label: "Daily Cross-Region Ingress Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_region_activity.total_data_ingress\":\"#7CB342\"},\"defaults_version\":1}' %}{{ drill_ingress_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_region_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The total volume of data injected (Ingress) into Google Cloud Storage buckets from external locations. Visualizations display formatted units (e.g., 'GiB'), while exports use the raw value scaled to the 'Throughput Size Unit' parameter."
  }

  measure: total_requested_locations {
    value_format_name: decimal_0
    group_label: "Inventory overview"
    label: "Total requested locations"
    type: count_distinct
    sql: ${request_location} ;;
    drill_fields: [location_inventory_drill*]
    description: "The number of unique regions or zones that interacted with the buckets. Use this to measure the geographic spread of your data consumers and identify where traffic is originating or terminating."
  }

  measure: traffic_percentage {
    label: "Traffic percent"
    type: number
    sql: 1.0 * ${selected_measure} / NULLIF(${bucket_totals_summary.selected_measure}, 0) ;;
    value_format_name: percent_2
    drill_fields: [traffic_distribution_drill*]
    link: {
      label: "Bucket-Grouped Regional Traffic Distribution (Table)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_labels\":{\"bucket_region_activity.selected_measure\":\"Total Requested Region\",\"bucket_totals_summary.selected_measure\":\"Total Bucket Origin\"},\"series_cell_visualizations\":{\"bucket_region_activity.selected_measure\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}},\"bucket_region_activity.traffic_percentage\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E0F7FA\",\"#2BB8CA\"]}},\"bucket_totals_summary.selected_measure\":{\"is_active\":false}},\"defaults_version\":1}' %}{{ drill_traffic_distribution._link | replace: '&limit=500', '' }}&f[bucket_region_activity.bucket_name]=&f[bucket_region_activity.request_location]=&f[bucket_region_activity.aggregate_function]={{ aggregate_function._parameter_value | replace: '_', '^_' | url_encode }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_totals_summary.selected_measure+desc,bucket_region_activity.bucket_name+asc,bucket_region_activity.traffic_percentage+desc&limit=100"
    }
    link: {
      label: "Single-Bucket Traffic Share by Request Region (Bar Chart)"
      url: "{% if bucket_name._is_selected and bucket_name._value != blank %}{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"bucket_region_activity.traffic_percentage\":\"#2BB8CA\"},\"defaults_version\":1}' %}{{ drill_single_bucket_traffic_share._link | replace: '&limit=500', '' }}&f[bucket_region_activity.bucket_name]={{ bucket_name._value | replace: '_', '^_' | url_encode }}&f[bucket_region_activity.request_location]=&f[bucket_region_activity.aggregate_function]={{ aggregate_function._parameter_value | replace: '_', '^_' | url_encode }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_region_activity.traffic_percentage+desc&limit=15{% elsif _filters['bucket_region_activity.bucket_name'] != blank %}{% unless _filters['bucket_region_activity.bucket_name'] contains ',' %}{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"bucket_region_activity.traffic_percentage\":\"#2BB8CA\"},\"defaults_version\":1}' %}{{ drill_single_bucket_traffic_share._link | replace: '&limit=500', '' }}&f[bucket_region_activity.request_location]=&f[bucket_region_activity.aggregate_function]={{ aggregate_function._parameter_value | replace: '_', '^_' | url_encode }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_region_activity.traffic_percentage+desc&limit=15{% endunless %}{% endif %}"
    }
    description: "The percentage of the bucket's total traffic that is attributed to this specific request location."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Aid Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Period over Period (PoP) Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: total_buckets_current {
    group_label: "Period-over-Period"
    label: "Total buckets (current period)"
    type: count_distinct
    sql:
    {% if analysis_date_filter._is_filtered %}
      CASE
        WHEN {% condition analysis_date_filter %} ${snapshot_start_raw} {% endcondition %}
        THEN ${bucket_name}
      END
    {% else %}
      ${bucket_name}
    {% endif %} ;;
    drill_fields: [pop_buckets_drill*]
    value_format_name: dynamic_thousands
    description: "The count of unique buckets with active traffic specifically within the selected analysis period."
  }

  measure: total_buckets_pop_change {
    group_label: "Period-over-Period"
    label: "Total buckets (PoP change)"
    type: number
    sql:
    {% if analysis_date_filter._is_filtered %}
      SAFE_DIVIDE(
        (${total_buckets_current} - ${total_buckets_previous}),
        ${total_buckets_previous}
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
    drill_fields: [pop_buckets_drill*]
    description: "The percentage change in the number of active buckets compared to the previous period."
  }

  measure: total_buckets_previous {
    group_label: "Period-over-Period"
    label: "Total buckets (previous period)"
    type: count_distinct
    sql:
    {% if analysis_date_filter._is_filtered %}
      CASE
        WHEN ${snapshot_start_raw} >=
          TIMESTAMP_SUB(CAST({% date_start analysis_date_filter %} AS TIMESTAMP),
          INTERVAL TIMESTAMP_DIFF(CAST({% date_end analysis_date_filter %} AS TIMESTAMP), CAST({% date_start analysis_date_filter %} AS TIMESTAMP), SECOND) SECOND)
        AND
          ${snapshot_start_raw} < CAST({% date_start analysis_date_filter %} AS TIMESTAMP)
        THEN ${bucket_name}
      END
    {% else %}
      NULL
    {% endif %};;
    drill_fields: [pop_buckets_drill*]
    value_format_name: dynamic_thousands
    description: "The count of unique buckets with active traffic during the timeframe immediately preceding the selected analysis period."
  }

  measure: total_data_egress_current {
    group_label: "Period-over-Period"
    label: "Total data egress (current period)"
    type: sum
    value_format_name: dynamic_thousands_2
    sql:
      {% if analysis_date_filter._is_filtered %}
        CASE WHEN
          {% condition analysis_date_filter %} ${snapshot_start_raw} {% endcondition %}
        THEN
          {% if throughput_size_unit._parameter_value == "PiB" %}
            CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 5))
          {% elsif throughput_size_unit._parameter_value == "TiB" %}
            CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 4))
          {% elsif throughput_size_unit._parameter_value == "GiB" %}
            CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 3))
          {% elsif throughput_size_unit._parameter_value == "MiB" %}
            CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 2))
          {% elsif throughput_size_unit._parameter_value == "KiB" %}
            CAST(${TABLE}.responseBytes AS FLOAT64) / (1024)
          {% else %}
            CAST(${TABLE}.responseBytes AS FLOAT64)
          {% endif %}
        ELSE 0
        END
      {% else %}
        {% if throughput_size_unit._parameter_value == "PiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 5))
        {% elsif throughput_size_unit._parameter_value == "TiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 4))
        {% elsif throughput_size_unit._parameter_value == "GiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 3))
        {% elsif throughput_size_unit._parameter_value == "MiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 2))
        {% elsif throughput_size_unit._parameter_value == "KiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (1024)
        {% else %}
          CAST(${TABLE}.responseBytes AS FLOAT64)
        {% endif %}
      {% endif %} ;;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = throughput_size_unit._parameter_value %}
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
    link: {
      label: "PoP Comparison: Current vs Previous Egress by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_region_activity.total_data_egress_current\":\"#1A73E8\",\"bucket_region_activity.total_data_egress_previous\":\"#9FA8DA\"},\"y_axes\":[{\"label\":\"Total Data Egress (' | append: throughput_size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"bucket_region_activity.total_data_egress_current\",\"id\":\"bucket_region_activity.total_data_egress_current\",\"name\":\"Current Period\"},{\"axisId\":\"bucket_region_activity.total_data_egress_previous\",\"id\":\"bucket_region_activity.total_data_egress_previous\",\"name\":\"Previous Period\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_pop_egress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_region_activity.total_data_egress_current+desc&limit=15"
    }
    link: {
      label: "Bucket-Grouped Regional Egress Distribution (Table)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_labels\":{\"bucket_region_activity.selected_measure\":\"Total Requested Region\",\"bucket_totals_summary.selected_measure\":\"Total Bucket Origin\"},\"series_cell_visualizations\":{\"bucket_region_activity.selected_measure\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}},\"bucket_region_activity.traffic_percentage\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E0F7FA\",\"#2BB8CA\"]}},\"bucket_totals_summary.selected_measure\":{\"is_active\":false}},\"defaults_version\":1}' %}{{ drill_traffic_distribution._link | replace: '&limit=500', '' }}&f[bucket_region_activity.aggregate_function]=total%5E_data%5E_egress{% if _filters['bucket_region_activity.analysis_date_filter'] != blank and _filters['bucket_region_activity.snapshot_start_time'] == blank and _filters['bucket_region_activity.snapshot_start_date'] == blank %}&f[bucket_region_activity.snapshot_start_time]={{ _filters['bucket_region_activity.analysis_date_filter'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_totals_summary.selected_measure+desc,bucket_region_activity.bucket_name+asc,bucket_region_activity.traffic_percentage+desc&limit=100"
    }
    link: {
      label: "Daily Cross-Region Egress Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_region_activity.total_data_egress\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_egress_over_time._link | replace: '&limit=500', '' }}{% if _filters['bucket_region_activity.analysis_date_filter'] != blank and _filters['bucket_region_activity.snapshot_start_time'] == blank and _filters['bucket_region_activity.snapshot_start_date'] == blank %}&f[bucket_region_activity.snapshot_start_time]={{ _filters['bucket_region_activity.analysis_date_filter'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_region_activity.snapshot_start_date+asc&limit=90"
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
      label: "PoP Comparison: Current vs Previous Egress by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_region_activity.total_data_egress_current\":\"#1A73E8\",\"bucket_region_activity.total_data_egress_previous\":\"#9FA8DA\"},\"y_axes\":[{\"label\":\"Total Data Egress (' | append: throughput_size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"bucket_region_activity.total_data_egress_current\",\"id\":\"bucket_region_activity.total_data_egress_current\",\"name\":\"Current Period\"},{\"axisId\":\"bucket_region_activity.total_data_egress_previous\",\"id\":\"bucket_region_activity.total_data_egress_previous\",\"name\":\"Previous Period\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_pop_egress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_region_activity.total_data_egress_current+desc&limit=15"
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
        ${snapshot_start_raw} >=
          TIMESTAMP_SUB(CAST({% date_start analysis_date_filter %} AS TIMESTAMP),
          INTERVAL TIMESTAMP_DIFF(CAST({% date_end analysis_date_filter %} AS TIMESTAMP), CAST({% date_start analysis_date_filter %} AS TIMESTAMP), SECOND) SECOND)
        AND
        ${snapshot_start_raw} < CAST({% date_start analysis_date_filter %} AS TIMESTAMP)
      THEN
        {% if throughput_size_unit._parameter_value == "PiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 5))
        {% elsif throughput_size_unit._parameter_value == "TiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 4))
        {% elsif throughput_size_unit._parameter_value == "GiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 3))
        {% elsif throughput_size_unit._parameter_value == "MiB" %}
          CAST(${TABLE}.responseBytes AS FLOAT64) / (POW(1024, 2))
        {% elsif throughput_size_unit._parameter_value == "KiB" %}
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
        {% assign u = throughput_size_unit._parameter_value %}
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
        {% condition analysis_date_filter %} ${snapshot_start_raw} {% endcondition %}
      THEN
        {% if throughput_size_unit._parameter_value == "PiB" %}
          CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 5))
        {% elsif throughput_size_unit._parameter_value == "TiB" %}
          CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 4))
        {% elsif throughput_size_unit._parameter_value == "GiB" %}
          CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 3))
        {% elsif throughput_size_unit._parameter_value == "MiB" %}
          CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 2))
        {% elsif throughput_size_unit._parameter_value == "KiB" %}
          CAST(${TABLE}.requestBytes AS FLOAT64) / (1024)
        {% else %}
          CAST(${TABLE}.requestBytes AS FLOAT64)
        {% endif %}
      ELSE 0
      END
    {% else %}
      {% if throughput_size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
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
        {% assign u = throughput_size_unit._parameter_value %}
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
      label: "PoP Comparison: Current vs Previous Ingress by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_region_activity.total_data_ingress_current\":\"#7CB342\",\"bucket_region_activity.total_data_ingress_previous\":\"#9FA8DA\"},\"y_axes\":[{\"label\":\"Total Data Ingress (' | append: throughput_size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"bucket_region_activity.total_data_ingress_current\",\"id\":\"bucket_region_activity.total_data_ingress_current\",\"name\":\"Current Period\"},{\"axisId\":\"bucket_region_activity.total_data_ingress_previous\",\"id\":\"bucket_region_activity.total_data_ingress_previous\",\"name\":\"Previous Period\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_pop_ingress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_region_activity.total_data_ingress_current+desc&limit=15"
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
      label: "PoP Comparison: Current vs Previous Ingress by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_region_activity.total_data_ingress_current\":\"#7CB342\",\"bucket_region_activity.total_data_ingress_previous\":\"#9FA8DA\"},\"y_axes\":[{\"label\":\"Total Data Ingress (' | append: throughput_size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"bucket_region_activity.total_data_ingress_current\",\"id\":\"bucket_region_activity.total_data_ingress_current\",\"name\":\"Current Period\"},{\"axisId\":\"bucket_region_activity.total_data_ingress_previous\",\"id\":\"bucket_region_activity.total_data_ingress_previous\",\"name\":\"Previous Period\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_pop_ingress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_region_activity.total_data_ingress_current+desc&limit=15"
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
            ${snapshot_start_raw} >=
              TIMESTAMP_SUB(CAST({% date_start analysis_date_filter %} AS TIMESTAMP),
              INTERVAL TIMESTAMP_DIFF(CAST({% date_end analysis_date_filter %} AS TIMESTAMP), CAST({% date_start analysis_date_filter %} AS TIMESTAMP), SECOND) SECOND)
            AND
            ${snapshot_start_raw} < CAST({% date_start analysis_date_filter %} AS TIMESTAMP)
          THEN
            {% if throughput_size_unit._parameter_value == "PiB" %}
              CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 5))
            {% elsif throughput_size_unit._parameter_value == "TiB" %}
              CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 4))
            {% elsif throughput_size_unit._parameter_value == "GiB" %}
              CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 3))
            {% elsif throughput_size_unit._parameter_value == "MiB" %}
              CAST(${TABLE}.requestBytes AS FLOAT64) / (POW(1024, 2))
            {% elsif throughput_size_unit._parameter_value == "KiB" %}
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
        {% assign u = throughput_size_unit._parameter_value %}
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

  measure: total_requested_locations_current {
    group_label: "Period-over-Period"
    label: "Total requested locations (current period)"
    type: count_distinct
    sql:
    {% if analysis_date_filter._is_filtered %}
      CASE
        WHEN {% condition analysis_date_filter %} ${snapshot_start_raw} {% endcondition %}
        THEN ${request_location}
      END
    {% else %}
      ${request_location}
    {% endif %} ;;
    drill_fields: [pop_locations_drill*]
    value_format_name: dynamic_thousands
    description: "The number of unique regions or zones active specifically within the selected analysis period."
  }

  measure: total_requested_locations_pop_change {
    group_label: "Period-over-Period"
    label: "Total requested locations (PoP change)"
    type: number
    sql:
    {% if analysis_date_filter._is_filtered %}
      SAFE_DIVIDE(
        (${total_requested_locations_current} - ${total_requested_locations_previous}),
        ${total_requested_locations_previous}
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
    drill_fields: [pop_locations_drill*]
    description: "The percentage change in the number of unique requested locations compared to the previous period."
  }

  measure: total_requested_locations_previous {
    group_label: "Period-over-Period"
    label: "Total requested locations (previous period)"
    type: count_distinct
    sql:
    {% if analysis_date_filter._is_filtered %}
      CASE
        WHEN ${snapshot_start_raw} >=
          TIMESTAMP_SUB(CAST({% date_start analysis_date_filter %} AS TIMESTAMP),
          INTERVAL TIMESTAMP_DIFF(CAST({% date_end analysis_date_filter %} AS TIMESTAMP), CAST({% date_start analysis_date_filter %} AS TIMESTAMP), SECOND) SECOND)
        AND
          ${snapshot_start_raw} < CAST({% date_start analysis_date_filter %} AS TIMESTAMP)
        THEN ${request_location}
      END
    {% else %}
      NULL
    {% endif %};;
    drill_fields: [pop_locations_drill*]
    value_format_name: dynamic_thousands
    description: "The number of unique regions or zones active during the timeframe immediately preceding the selected analysis period."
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
      label: "Total data egress"
      value: "total_data_egress"
    }

    allowed_value: {
      label: "Total data ingress"
      value: "total_data_ingress"
    }

    default_value: "total_data_egress"
    description: "This parameter allows users to specify the desired measure for the selected measure metric. The default value, 'Total Data Egress'."
  }

  parameter: throughput_size_unit {
    type: unquoted
    label: "Throughput size unit"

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
    description: "This parameter allows users to select the desired byte unit for the throughput storage size visualizations and file downloads (CSV, Sheets). The default value is GiB."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Drill Helper Measures ----------------------
  # --------------------------------------------------------------------------------------------------------

  measure: drill_egress_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_data_egress]
    description: "Drill helper for Top-N cross-region egress buckets (1 dim + 1 measure)."
  }

  measure: drill_egress_by_region_pair {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_location, request_location, total_buckets, total_data_egress]
    description: "Unpivoted drill helper for Top-20 cross-region & Outside-GCP egress corridors ranked globally by total egress volume (scales cleanly past 150+ locations)."
  }

  measure: drill_egress_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [snapshot_start_date, total_data_egress]
    description: "Drill helper for daily cross-region egress trend."
  }

  measure: drill_ingress_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_data_ingress]
    description: "Drill helper for Top-N cross-region ingress buckets (1 dim + 1 measure)."
  }

  measure: drill_ingress_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [snapshot_start_date, total_data_ingress]
    description: "Drill helper for daily cross-region ingress trend."
  }

  measure: drill_pop_egress_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_data_egress_current, total_data_egress_previous]
    description: "PoP drill helper comparing current vs previous period egress across top buckets."
  }

  measure: drill_pop_ingress_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_data_ingress_current, total_data_ingress_previous]
    description: "PoP drill helper comparing current vs previous period ingress across top buckets."
  }

  measure: drill_selected_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, selected_measure]
    description: "Parameter-aware drill helper for Top-N buckets by selected transfer metric."
  }

  measure: drill_selected_over_time {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [snapshot_start_date, selected_measure]
    description: "Parameter-aware drill helper for daily selected transfer trend."
  }

  measure: drill_single_bucket_traffic_share {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [request_location, traffic_percentage]
    description: "Single-unit drill helper plotting request_location vs traffic_percentage (%) for one scoped bucket while preserving active date/unit filters."
  }

  measure: drill_traffic_distribution {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [traffic_distribution_drill*]
    description: "Bucket-grouped drill helper pairing bucket_name, bucket_location, request_location, selected_measure, traffic_percentage, and bucket_totals_summary.selected_measure."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Sets (Drill Fields) ------------------------
  # --------------------------------------------------------------------------------------------------------

  set: bucket_inventory_drill {
    fields: [
      bucket_name,
      bucket_location,
      total_data_egress,
      total_data_ingress
    ]
  }

  set: detail {
    fields: [
      bucket_name,
      project_attributes.project_id,
      bucket_location,
      request_location,
      total_data_egress,
      traffic_percentage,
      bucket_totals_summary.selected_measure
    ]
  }

  set: ingress_drill {
    fields: [
      bucket_name,
      project_attributes.project_id,
      bucket_location,
      request_location,
      total_data_ingress,
      total_data_egress
    ]
  }

  set: location_inventory_drill {
    fields: [
      request_location,
      total_buckets,
      total_data_egress,
      total_data_ingress
    ]
  }

  set: pop_buckets_drill {
    fields: [
      project_attributes.project_id,
      bucket_location,
      total_buckets_current,
      total_buckets_previous,
      total_buckets_pop_change
    ]
  }

  set: pop_egress_drill {
    fields: [
      bucket_name,
      bucket_location,
      request_location,
      total_data_egress_current,
      total_data_egress_previous,
      total_data_egress_pop_change
    ]
  }

  set: pop_ingress_drill {
    fields: [
      bucket_name,
      bucket_location,
      request_location,
      total_data_ingress_current,
      total_data_ingress_previous,
      total_data_ingress_pop_change
    ]
  }

  set: pop_locations_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      bucket_location,
      total_requested_locations_current,
      total_requested_locations_previous,
      total_requested_locations_pop_change
    ]
  }

  set: traffic_distribution_drill {
    fields: [
      bucket_name,
      project_attributes.project_id,
      bucket_location,
      request_location,
      selected_measure,
      traffic_percentage,
      bucket_totals_summary.selected_measure
    ]
  }

  drill_fields: [traffic_distribution_drill*]
}
