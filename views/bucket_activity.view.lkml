# -------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Feb 12, 2026
# Modified Date: Dec 9, 2026
# Purpose: Contains information about the Bucket Activity View Table inside the Storage Intelligence linked Dataset.
# --------------------------------------------------------------------------

view: bucket_activity {

  sql_table_name: `@{PROJECT_ID}.@{BIGQUERY_DATASET}.bucket_activity_view` ;;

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
        COALESCE(${TABLE}.location, ''), '_',
        COALESCE(CAST(${TABLE}.project AS STRING), ''), '_',
        COALESCE(CAST(${TABLE}.totalRequests AS STRING), '0')
      );;
    description: "A hidden, system-generated, universally unique identifier (UUID) stored as a string. This field serves as the primary key for each bucket log, ensuring unique identification across the system. UUIDs are generated using the GENERATE UUID function."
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
      url: "https://console.cloud.google.com/storage/browser/{{ value | encode_uri }}{% if project_attributes.project_id._value != blank %}?project={{ project_attributes.project_id._value | url_encode }}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    link: {
      label: "Explore Bucket Configuration & Security"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_attributes?fields=bucket_attributes.bucket_name,bucket_attributes.location,bucket_attributes.storage_class,bucket_attributes.public_access_prevention,bucket_attributes.uniform_bucket_level_access_status,bucket_attributes.bucket_default_encryption,bucket_attributes.total_storage_size&f[bucket_attributes.bucket_name]={{ value | url_encode }}&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Explore Recent Object Events for Bucket"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.response_status,object_events.error_reason,object_events.request_processing_time&f[object_events.bucket_name]={{ value | url_encode }}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The name of the Google Cloud Storage (GCS) bucket from which data is being sourced."
  }

  dimension: count2xx_preaggregated {
    label: "Count (2xx) responses - pre-aggregated"
    hidden: yes
    type: number
    sql: ${TABLE}.count2xx ;;
    description: "Aggregated hourly count of successful (2xx) responses per bucket (pre-calculated from the bucket_activity table)."
  }

  dimension: count400_preaggregated {
    label: "Count (400) responses - pre-aggregated"
    hidden: yes
    type: number
    sql: ${TABLE}.count400 ;;
    description: "Aggregated hourly count of 400 error responses per bucket (pre-calculated from the bucket_activity table)."
  }

  dimension: count401_preaggregated {
    label: "Count (401) responses - pre-aggregated"
    hidden: yes
    type: number
    sql: ${TABLE}.count401 ;;
    description: "Aggregated hourly count of 401 error responses per bucket (pre-calculated from the bucket_activity table)."
  }

  dimension: count403_preaggregated {
    label: "Count (403) responses - pre-aggregated"
    hidden: yes
    type: number
    sql: ${TABLE}.count403 ;;
    description: "The count of 'Permission Denied' (403) errors. Indicates attempts to access data without proper authorization. Use this to analyze security blocks or access control issues."
  }

  dimension: count429_preaggregated {
    label: "Count (429) responses - pre-aggregated"
    hidden: yes
    type: number
    sql: ${TABLE}.count429 ;;
    description: "Aggregated hourly count of 429 error responses per bucket (pre-calculated from the bucket_activity table)."
  }

  dimension: count4xx_preaggregated {
    label: "Count (4xx) responses - pre-aggregated"
    hidden: yes
    type: number
    sql: ${TABLE}.count4xx ;;
    description: "Aggregated hourly count of (4xx) error responses per bucket (pre-calculated from the bucket_activity table)."
  }

  dimension: count5xx_preaggregated {
    label: "Count (5xx) responses - pre-aggregated"
    hidden: yes
    type: number
    sql: ${TABLE}.count5xx ;;
    description: "Aggregated hourly count of (5xx) error responses per bucket (pre-calculated from the bucket_activity table)."
  }

  dimension: generation {
    label: "Generation"
    type: string
    sql: CAST(${TABLE}.generation AS STRING) ;;
    description: "The specific version ID (metageneration) of the bucket. Use this to distinguish between different lifecycle versions of the same bucket name."
  }

  dimension: location {
    label: "Location"
    type: string
    sql: ${TABLE}.location ;;
    drill_fields: [project_attributes.project_id, bucket_name]
    description: "The region or multi-region location of the source Google Cloud Storage (GCS) bucket."
  }

  dimension: project {
    label: "Project number"
    type: string
    sql: CAST(${TABLE}.project AS STRING) ;;
    drill_fields: [bucket_name, location]
    description: "The Google Cloud project number associated with the project that contains the bucket."
  }

  dimension: top_prefixes_429_errors {
    group_label: "Top prefixes (hotspots)"
    hidden: yes
    label: "Top prefixes 429 errors"
    sql: ${TABLE}.topPrefixes429Errors ;;
    description: "A ranked list of the top object prefixes that experienced the highest volume of 429 (Too Many Requests) errors during the hourly capture period."
  }

  dimension: top_prefixes_highest_operations {
    group_label: "Top prefixes (hotspots)"
    hidden: yes
    label: "Top prefixes highest operations"
    sql: ${TABLE}.topPrefixesHighestOperations ;;
    description: "A ranked list of the top object prefixes that experienced the highest volume of operations during the hourly capture period."
  }

  dimension: top_prefixes_request_bytes {
    group_label: "Top prefixes (hotspots)"
    hidden: yes
    label: "Top prefixes request bytes"
    sql: ${TABLE}.topPrefixesRequestBytes ;;
    description: "A ranked list of the top object prefixes that experienced the highest volume of requests during the hourly capture period."
  }

  dimension: top_prefixes_response_bytes {
    group_label: "Top prefixes (hotspots)"
    hidden: yes
    label: "Top prefixes response bytes"
    sql: ${TABLE}.topPrefixesResponseBytes ;;
    description: "A ranked list of the top object prefixes that experienced the highest volume of responses during the hourly capture period."
  }

  dimension: total_deletes_preaggregated {
    label: "Total delete requests - pre-aggregated"
    hidden: yes
    type: number
    sql: ${TABLE}.totalDeletes ;;
    description: "Aggregated hourly sum of DELETE requests per bucket (pre-calculated from the bucket_activity table)."
  }

  dimension: total_lists_preaggregated {
    label: "Total list requests - pre-aggregated"
    hidden: yes
    type: number
    sql: ${TABLE}.totalLists ;;
    description: "Aggregated hourly sum of LIST requests per bucket (pre-calculated from the bucket_activity table)."
  }

  dimension: total_reads_preaggregated {
    label: "Total read requests - pre-aggregated"
    hidden: yes
    type: number
    sql: ${TABLE}.totalReads ;;
    description: "Aggregated hourly sum of READ requests per bucket (pre-calculated from the bucket_activity table)."
  }

  dimension: total_request_bytes_preaggregated {
    label: "Total request bytes - pre-aggregated"
    hidden: yes
    type: number
    value_format: "#,##0.00"
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        ${TABLE}.totalRequestBytes / POW(1024, 5)
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        ${TABLE}.totalRequestBytes / POW(1024, 4)
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        ${TABLE}.totalRequestBytes / POW(1024, 3)
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.totalRequestBytes / POW(1024, 2)
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        ${TABLE}.totalRequestBytes / 1024
      {% else %}
        ${TABLE}.totalRequestBytes
      {% endif %};;
    description: "The volume of data requested (throughput/bandwidth). Note: The unit (e.g., GiB, TiB) changes based on the 'throughput_size_unit' parameter selection."
  }

  dimension: total_requests_preaggregated {
    label: "Total requests - pre-aggregated"
    hidden: yes
    type: number
    sql: ${TABLE}.totalRequests ;;
    description: "Aggregated hourly sum of requests per bucket (pre-calculated from the bucket_activity table)."
  }

  dimension: total_response_bytes_preaggregated {
    label: "Total response bytes - pre-aggregated"
    hidden: yes
    type: number
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        ${TABLE}.totalResponseBytes / POW(1024, 5)
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        ${TABLE}.totalResponseBytes / POW(1024, 4)
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        ${TABLE}.totalResponseBytes / POW(1024, 3)
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.totalResponseBytes / POW(1024, 2)
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        ${TABLE}.totalResponseBytes / 1024
      {% else %}
        ${TABLE}.totalResponseBytes
      {% endif %};;
    description: "Aggregated hourly sum of response bytes (pre-calculated from the bucket_activity table)."
  }

  dimension: total_updates_preaggregated {
    label: "Total update requests - pre-aggregated"
    hidden: yes
    type: number
    sql: ${TABLE}.totalUpdates ;;
    description: "Aggregated hourly sum of UPDATE requests per bucket (pre-calculated from the bucket_activity table)."
  }

  dimension: total_writes_preaggregated {
    label: "Total write requests - pre-aggregated"
    hidden: yes
    type: number
    sql: ${TABLE}.totalWrites ;;
    description: "Aggregated hourly sum of WRITE requests per bucket (pre-calculated from the bucket_activity table)."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Date Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension_group:  snapshot_end {
    group_label: "Snapshot end time"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.snapshotEndTime ;;
    description: "The snapshotEndTime field in the GCS Storage Intelligence - Bucket Activity table is a timestamp string in RFC 3339 format. It represents the point-in-time when the bucket activity logs finished capturing the requests during an hourly based time."
  }

  dimension_group:  snapshot_start {
    group_label: "Snapshot start time"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, month_name]
    sql: ${TABLE}.snapshotStartTime ;;
    description: "The snapshotStartTime field in the GCS Storage Intelligence - Bucket Activity table is a timestamp string in RFC 3339 format. It represents the point-in-time when the bucket activity logs started capturing the requests during an hourly based time."
  }

  dimension: snapshot_start_date_hour {
    group_label: "Snapshot start time"
    label: "Date and Hour"
    type: date_time
    sql: TIMESTAMP_TRUNC(${TABLE}.snapshotStartTime, HOUR) ;;
    description: "The snapshotStartTime field in the GCS Storage Intelligence - Bucket Activity table is a timestamp string in RFC 3339 format. It represents the point-in-time when the bucket activity logs started capturing the requests during an hourly based time."
    html: {{ value | date: "%Y-%m-%d %H:00" }} ;;
  }

  dimension: snapshot_start_dynamic {
    hidden: yes
    label_from_parameter: date_granularity
    group_label: "Snapshot start time"
    description: "Dynamic date field that changes based on the Parameter selection: Date Granularity."
    type: date_time
    sql:
      {% if date_granularity._parameter_value == 'date_hour' %}
        TIMESTAMP_TRUNC(${TABLE}.snapshotStartTime, HOUR)
      {% elsif date_granularity._parameter_value == 'date' %}
        TIMESTAMP_TRUNC(${TABLE}.snapshotStartTime, DAY)
      {% elsif date_granularity._parameter_value == 'year_month' %}
        TIMESTAMP_TRUNC(${TABLE}.snapshotStartTime, MONTH)
      {% elsif date_granularity._parameter_value == 'month_name' %}
        TIMESTAMP_TRUNC(${TABLE}.snapshotStartTime, MONTH)
      {% else %}
        TIMESTAMP_TRUNC(${TABLE}.snapshotStartTime, HOUR)
      {% endif %} ;;

    html:
      {% if date_granularity._parameter_value == 'date_hour' %}
        {{ rendered_value | date: "%Y-%m-%d %H:00" }}
      {% elsif date_granularity._parameter_value == 'date' %}
        {{ rendered_value | date: "%Y-%m-%d" }}
      {% elsif date_granularity._parameter_value == 'year_month' %}
        {{ rendered_value | date: "%Y %B" }}
      {% elsif date_granularity._parameter_value == 'month_name' %}
        {{ rendered_value | date: "%B" }}
      {% else %}
        {{ rendered_value }}
      {% endif %} ;;
  }

  dimension: snapshot_start_time_year_month {
    hidden: yes
    group_label: "Snapshot start time"
    label: "Year month"
    type: date
    sql: TIMESTAMP_TRUNC(${TABLE}.snapshotStartTime, MONTH) ;;
    html:
      {{ value | date: "%B %Y" }} ;;
    description: "The snapshotStartTime field in the GCS Storage Intelligence - Bucket Activity table is a timestamp string in RFC 3339 format. It represents the point-in-time when the bucket activity logs started capturing the requests during an hourly based time."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: error_rate {
    group_label: "Request status"
    label: "Error Rate"
    type: number
    value_format_name: percent_2
    sql: (${total_client_error_responses} + ${total_server_error_responses}) / NULLIF(${total_requests}, 0) ;;
    drill_fields: [error_drill*]
    link: {
      label: "Latest 100 Failed Events HTTP >= 400 (Object Events)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.response_status,object_events.error_reason,object_events.request_processing_time&f[object_events.is_error_request]=Yes{% if bucket_name._in_query %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['bucket_activity.bucket_name'] | url_encode }}{% endif %}{% if location._in_query %}{% if location._value != blank %}&f[object_events.location]={{ location._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.location'] != blank %}&f[object_events.location]={{ _filters['bucket_activity.location'] | url_encode }}{% endif %}{% if project_attributes.project_id._in_query %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% if snapshot_start_date._in_query %}{% if snapshot_start_date._value != blank %}&f[object_events.request_completion_date]={{ snapshot_start_date._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.snapshot_start_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['bucket_activity.snapshot_start_date'] | url_encode }}{% endif %}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Top 25 Buckets by Error Rate (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.error_rate\":\"#EA4335\"},\"defaults_version\":1}' %}{{ drill_error_rate_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.error_rate+desc&limit=25"
    }
    link: {
      label: "Daily Error Rate Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.error_rate\":\"#EA4335\"},\"defaults_version\":1}' %}{{ drill_error_rate_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The percentage of total HTTP requests that resulted in a failure. It defines failure as the sum of all Client (4xx) and Server (5xx) errors divided by the total number of requests."
  }

  measure: maximum_data_egress {
    group_label: "Data transfer"
    label: "Maximum data egress"
    type: max
    value_format: "#,##0.00"
    hidden: yes
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.totalResponseBytes / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        ${TABLE}.totalResponseBytes / (1024)
      {% else %}
        ${TABLE}.totalResponseBytes
      {% endif %};;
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
    description: "The highest volume of data transferred out of Google Cloud Storage (GCS) observed during the selected period. The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: maximum_data_ingress {
    group_label: "Data transfer"
    label: "Maximum data ingress"
    type: max
    hidden: yes
    value_format: "#,##0.00"
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.totalRequestBytes / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        ${TABLE}.totalRequestBytes / (1024)
      {% else %}
        ${TABLE}.totalRequestBytes
      {% endif %};;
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
    description: "The highest volume of data transferred into Google Cloud Storage (GCS) observed during the selected period. The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: median_data_egress {
    group_label: "Data transfer"
    label: "Median data egress"
    type: number
    value_format: "#,##0.00"
    hidden: yes
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalResponseBytes AS FLOAT64), 100)[OFFSET(50)] / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalResponseBytes AS FLOAT64), 100)[OFFSET(50)] / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalResponseBytes AS FLOAT64), 100)[OFFSET(50)] / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        APPROX_QUANTILES(${TABLE}.totalResponseBytes, 100) [OFFSET(50)] / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        APPROX_QUANTILES(${TABLE}.totalResponseBytes, 100)[OFFSET(50)] / (1024)
      {% else %}
        APPROX_QUANTILES(${TABLE}.totalResponseBytes, 100)[OFFSET(50)]
      {% endif %};;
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
    description: "The median (50th percentile) volume of data transferred out of Google Cloud Storage (GCS). The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: median_data_ingress {
    group_label: "Data transfer"
    label: "Median data ingress"
    type: number
    value_format: "#,##0.00"
    hidden: yes
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalRequestBytes AS FLOAT64), 100)[OFFSET(50)] / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalRequestBytes AS FLOAT64), 100)[OFFSET(50)] / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalRequestBytes AS FLOAT64), 100)[OFFSET(50)] / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        APPROX_QUANTILES(${TABLE}.totalRequestBytes, 100) [OFFSET(50)] / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        APPROX_QUANTILES(${TABLE}.totalRequestBytes, 100)[OFFSET(50)] / (1024)
      {% else %}
        APPROX_QUANTILES(${TABLE}.totalRequestBytes, 100)[OFFSET(50)]
      {% endif %};;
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
    description: "The median (50th percentile) volume of data transferred into Google Cloud Storage (GCS). The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: minimum_data_egress {
    group_label: "Data transfer"
    label: "Minimum data egress"
    type: min
    value_format: "#,##0.00"
    hidden: yes
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.totalResponseBytes / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (1024)
      {% else %}
        CAST(${TABLE}.totalResponseBytes AS FLOAT64)
      {% endif %};;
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
    description: "The lowest volume of data transferred out of Google Cloud Storage (GCS) observed during the selected period. The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: minimum_data_ingress {
    group_label: "Data transfer"
    label: "Minimum data ingress"
    type: min
    hidden: yes
    value_format: "#,##0.00"
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.totalRequestBytes / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        ${TABLE}.totalRequestBytes / (1024)
      {% else %}
        ${TABLE}.totalRequestBytes
      {% endif %};;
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
    description: "The lowest volume of data transferred into Google Cloud Storage (GCS) observed during the selected period. The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: quarter_percentile_data_egress {
    group_label: "Data transfer"
    label: "25th percentile data egress"
    type: number
    value_format: "#,##0.00"
    hidden: yes
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalResponseBytes AS FLOAT64), 100)[OFFSET(25)] / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalResponseBytes AS FLOAT64), 100)[OFFSET(25)] / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalResponseBytes AS FLOAT64), 100)[OFFSET(25)] / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        APPROX_QUANTILES(${TABLE}.totalResponseBytes, 100) [OFFSET(25)] / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        APPROX_QUANTILES(${TABLE}.totalResponseBytes, 100)[OFFSET(25)] / (1024)
      {% else %}
        APPROX_QUANTILES(${TABLE}.totalResponseBytes, 100)[OFFSET(25)]
      {% endif %};;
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
    description: "The 25th percentile volume of data transferred out of Google Cloud Storage (GCS). The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: quarter_percentile_data_ingress {
    group_label: "Data transfer"
    label: "25th percentile data ingress"
    type: number
    value_format: "#,##0.00"
    hidden: yes
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalRequestBytes AS FLOAT64), 100)[OFFSET(25)] / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalRequestBytes AS FLOAT64), 100)[OFFSET(25)] / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalRequestBytes AS FLOAT64), 100)[OFFSET(25)] / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        APPROX_QUANTILES(${TABLE}.totalRequestBytes, 100) [OFFSET(25)] / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        APPROX_QUANTILES(${TABLE}.totalRequestBytes, 100)[OFFSET(25)] / (1024)
      {% else %}
        APPROX_QUANTILES(${TABLE}.totalRequestBytes, 100)[OFFSET(25)]
      {% endif %};;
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
    description: "The 25th percentile volume of data transferred into Google Cloud Storage (GCS). The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: selected_maximum {
    hidden: yes
    group_label: "Dynamic metrics"
    label_from_parameter: aggregate_function
    type: number
    value_format: "#,##0.00"
    sql:
      {% if aggregate_function._parameter_value == "total_400_error_responses" %}
        MAX(${count400_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_401_error_responses" %}
        MAX(${count401_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_403_error_responses" %}
        MAX(${count403_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_429_error_responses" %}
        MAX(${count429_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_client_error_responses" %}
        MAX(${count4xx_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_data_egress" %}
        ${maximum_data_egress}
      {% elsif aggregate_function._parameter_value == "total_data_ingress" %}
        ${maximum_data_ingress}
      {% elsif aggregate_function._parameter_value == "total_delete_requests" %}
        MAX(${total_deletes_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_list_requests" %}
        MAX(${total_lists_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_read_requests" %}
        MAX(${total_reads_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_requests" %}
        MAX(${total_requests_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_server_error_responses" %}
        MAX(${count5xx_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_success_responses" %}
        MAX(${count2xx_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_update_requests" %}
        MAX(${total_updates_preaggregated})
      {% else %}
        MAX(${total_requests_preaggregated})
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_data_egress" or aggregate_function._parameter_value == "total_data_ingress" %}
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
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% endif %}
    
      </a>
    ;;
    drill_fields: [bucket_name, location, snapshot_start_date, selected_maximum]
    description: "This measure allows users to select the maximum displayed aggregation. The selected function is determined by the 'Selected Metric' parameter."
  }

  measure: selected_measure {
    hidden: yes
    group_label: "Dynamic metrics"
    label_from_parameter: aggregate_function
    type: number
    value_format: "#,##0.00"
    sql:
      {% if aggregate_function._parameter_value == "total_400_error_responses" %}
        ${total_400_error_responses}
      {% elsif aggregate_function._parameter_value == "total_401_error_responses" %}
        ${total_401_error_responses}
      {% elsif aggregate_function._parameter_value == "total_403_error_responses" %}
        ${total_403_error_responses}
      {% elsif aggregate_function._parameter_value == "total_429_error_responses" %}
        ${total_429_error_responses}
      {% elsif aggregate_function._parameter_value == "total_client_error_responses" %}
        ${total_client_error_responses}
      {% elsif aggregate_function._parameter_value == "total_data_egress" %}
        ${total_data_egress}
      {% elsif aggregate_function._parameter_value == "total_data_ingress" %}
        ${total_data_ingress}
      {% elsif aggregate_function._parameter_value == "total_delete_requests" %}
        ${total_delete_requests}
      {% elsif aggregate_function._parameter_value == "total_list_requests" %}
        ${total_list_requests}
      {% elsif aggregate_function._parameter_value == "total_read_requests" %}
        ${total_read_requests}
      {% elsif aggregate_function._parameter_value == "total_requests" %}
        ${total_requests}
      {% elsif aggregate_function._parameter_value == "total_server_error_responses" %}
        ${total_server_error_responses}
      {% elsif aggregate_function._parameter_value == "total_success_responses" %}
        ${total_success_responses}
      {% elsif aggregate_function._parameter_value == "total_update_requests" %}
        ${total_update_requests}
      {% else %}
        ${total_requests}
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_data_egress" or aggregate_function._parameter_value == "total_data_ingress" %}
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
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% endif %}
    
      </a>
    ;;
    drill_fields: [bucket_name, location, snapshot_start_date, selected_measure, error_rate]
    link: {
      label: "Top 25 Buckets by Selected Metric (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.selected_measure\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_selected_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.selected_measure+desc&limit=25"
    }
    link: {
      label: "Daily Selected Metric Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.selected_measure\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_selected_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    description: "A dynamic measure that varies its calculation based on the 'Aggregate Function' parameter. It allows users to toggle the analysis between distinct metric types, ranging from simple request counts (e.g., Total Requests) to data transfer volumes (e.g., Data Egress)."
  }

  measure: selected_median {
    hidden: yes
    group_label: "Dynamic metrics"
    label_from_parameter: aggregate_function
    type: number
    value_format: "#,##0.00"
    sql:
      {% if aggregate_function._parameter_value == "total_400_error_responses" %}
        APPROX_QUANTILES(${count400_preaggregated}, 100)[OFFSET(50)]
      {% elsif aggregate_function._parameter_value == "total_401_error_responses" %}
        APPROX_QUANTILES(${count401_preaggregated}, 100)[OFFSET(50)]
      {% elsif aggregate_function._parameter_value == "total_403_error_responses" %}
        APPROX_QUANTILES(${count403_preaggregated}, 100)[OFFSET(50)]
      {% elsif aggregate_function._parameter_value == "total_429_error_responses" %}
        APPROX_QUANTILES(${count429_preaggregated}, 100)[OFFSET(50)]
      {% elsif aggregate_function._parameter_value == "total_client_error_responses" %}
        APPROX_QUANTILES(${count4xx_preaggregated}, 100)[OFFSET(50)]
      {% elsif aggregate_function._parameter_value == "total_data_egress" %}
        ${median_data_egress}
      {% elsif aggregate_function._parameter_value == "total_data_ingress" %}
        ${median_data_ingress}
      {% elsif aggregate_function._parameter_value == "total_delete_requests" %}
        APPROX_QUANTILES(${total_deletes_preaggregated}, 100)[OFFSET(50)]
      {% elsif aggregate_function._parameter_value == "total_list_requests" %}
        APPROX_QUANTILES(${total_lists_preaggregated}, 100)[OFFSET(50)]
      {% elsif aggregate_function._parameter_value == "total_read_requests" %}
        APPROX_QUANTILES(${total_reads_preaggregated}, 100)[OFFSET(50)]
      {% elsif aggregate_function._parameter_value == "total_requests" %}
        APPROX_QUANTILES(${total_requests_preaggregated}, 100)[OFFSET(50)]
      {% elsif aggregate_function._parameter_value == "total_server_error_responses" %}
        APPROX_QUANTILES(${count5xx_preaggregated}, 100)[OFFSET(50)]
      {% elsif aggregate_function._parameter_value == "total_success_responses" %}
        APPROX_QUANTILES(${count2xx_preaggregated}, 100)[OFFSET(50)]
      {% elsif aggregate_function._parameter_value == "total_update_requests" %}
        APPROX_QUANTILES(${total_updates_preaggregated}, 100)[OFFSET(50)]
      {% else %}
        APPROX_QUANTILES(${total_requests_preaggregated}, 100)[OFFSET(50)]
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_data_egress" or aggregate_function._parameter_value == "total_data_ingress" %}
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
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% endif %}
    
      </a>
    ;;
    drill_fields: [bucket_name, location, snapshot_start_date, selected_median]
    description: "The median (50th percentile) value of the specific metric currently selected in the 'Aggregate Function' parameter. Use this to identify typical performance or usage levels, effectively filtering out extreme outliers."
  }

  measure: selected_minimum {
    hidden: yes
    group_label: "Dynamic metrics"
    label_from_parameter: aggregate_function
    type: number
    value_format: "#,##0.00"
    sql:
      {% if aggregate_function._parameter_value == "total_400_error_responses" %}
        MIN(${count400_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_401_error_responses" %}
        MIN(${count401_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_403_error_responses" %}
        MIN(${count403_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_429_error_responses" %}
        MIN(${count429_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_client_error_responses" %}
        MIN(${count4xx_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_data_egress" %}
        ${minimum_data_egress}
      {% elsif aggregate_function._parameter_value == "total_data_ingress" %}
        ${minimum_data_ingress}
      {% elsif aggregate_function._parameter_value == "total_delete_requests" %}
        MIN(${total_deletes_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_list_requests" %}
        MIN(${total_lists_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_read_requests" %}
        MIN(${total_reads_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_requests" %}
        MIN(${total_requests_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_server_error_responses" %}
        MIN(${count5xx_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_success_responses" %}
        MIN(${count2xx_preaggregated})
      {% elsif aggregate_function._parameter_value == "total_update_requests" %}
        MIN(${total_updates_preaggregated})
      {% else %}
        MIN(${total_requests_preaggregated})
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_data_egress" or aggregate_function._parameter_value == "total_data_ingress" %}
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
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% endif %}
    
      </a>
    ;;
    drill_fields: [bucket_name, location, snapshot_start_date, selected_minimum]
    description: "The minimum value of the specific metric currently selected in the 'Aggregate Function' parameter. Use this to identify the lowest observed activity levels or baseline performance."
  }

  measure: selected_quarter_percentile {
    hidden: yes
    group_label: "Dynamic metrics"
    label_from_parameter: aggregate_function
    type: number
    value_format: "#,##0.00"
    sql:
      {% if aggregate_function._parameter_value == "total_400_error_responses" %}
        APPROX_QUANTILES(${count400_preaggregated}, 100)[OFFSET(25)]
      {% elsif aggregate_function._parameter_value == "total_401_error_responses" %}
        APPROX_QUANTILES(${count401_preaggregated}, 100)[OFFSET(25)]
      {% elsif aggregate_function._parameter_value == "total_403_error_responses" %}
        APPROX_QUANTILES(${count403_preaggregated}, 100)[OFFSET(25)]
      {% elsif aggregate_function._parameter_value == "total_429_error_responses" %}
        APPROX_QUANTILES(${count429_preaggregated}, 100)[OFFSET(25)]
      {% elsif aggregate_function._parameter_value == "total_client_error_responses" %}
        APPROX_QUANTILES(${count4xx_preaggregated}, 100)[OFFSET(25)]
      {% elsif aggregate_function._parameter_value == "total_data_egress" %}
        ${quarter_percentile_data_egress}
      {% elsif aggregate_function._parameter_value == "total_data_ingress" %}
        ${quarter_percentile_data_ingress}
      {% elsif aggregate_function._parameter_value == "total_delete_requests" %}
        APPROX_QUANTILES(${total_deletes_preaggregated}, 100)[OFFSET(25)]
      {% elsif aggregate_function._parameter_value == "total_list_requests" %}
        APPROX_QUANTILES(${total_lists_preaggregated}, 100)[OFFSET(25)]
      {% elsif aggregate_function._parameter_value == "total_read_requests" %}
        APPROX_QUANTILES(${total_reads_preaggregated}, 100)[OFFSET(25)]
      {% elsif aggregate_function._parameter_value == "total_requests" %}
        APPROX_QUANTILES(${total_requests_preaggregated}, 100)[OFFSET(25)]
      {% elsif aggregate_function._parameter_value == "total_server_error_responses" %}
        APPROX_QUANTILES(${count5xx_preaggregated}, 100)[OFFSET(25)]
      {% elsif aggregate_function._parameter_value == "total_success_responses" %}
        APPROX_QUANTILES(${count2xx_preaggregated}, 100)[OFFSET(25)]
      {% elsif aggregate_function._parameter_value == "total_update_requests" %}
        APPROX_QUANTILES(${total_updates_preaggregated}, 100)[OFFSET(25)]
      {% else %}
        APPROX_QUANTILES(${total_requests_preaggregated}, 100)[OFFSET(25)]
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_data_egress" or aggregate_function._parameter_value == "total_data_ingress" %}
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
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% endif %}
    
      </a>
    ;;
    drill_fields: [bucket_name, location, snapshot_start_date, selected_quarter_percentile]
    description: "The 25th percentile value of the specific metric currently selected in the 'Aggregate Function' parameter. This threshold indicates that 25% of the observed values fall below this number."
  }

  measure: selected_three_quarter_percentile{
    hidden: yes
    group_label: "Dynamic metrics"
    label_from_parameter: aggregate_function
    type: number
    value_format: "#,##0.00"
    sql:
      {% if aggregate_function._parameter_value == "total_400_error_responses" %}
        APPROX_QUANTILES(${count400_preaggregated}, 100)[OFFSET(75)]
      {% elsif aggregate_function._parameter_value == "total_401_error_responses" %}
        APPROX_QUANTILES(${count401_preaggregated}, 100)[OFFSET(75)]
      {% elsif aggregate_function._parameter_value == "total_403_error_responses" %}
        APPROX_QUANTILES(${count403_preaggregated}, 100)[OFFSET(75)]
      {% elsif aggregate_function._parameter_value == "total_429_error_responses" %}
        APPROX_QUANTILES(${count429_preaggregated}, 100)[OFFSET(75)]
      {% elsif aggregate_function._parameter_value == "total_client_error_responses" %}
        APPROX_QUANTILES(${count4xx_preaggregated}, 100)[OFFSET(75)]
      {% elsif aggregate_function._parameter_value == "total_data_egress" %}
        ${three_quarter_percentile_data_egress}
      {% elsif aggregate_function._parameter_value == "total_data_ingress" %}
        ${three_quarter_percentile_data_ingress}
      {% elsif aggregate_function._parameter_value == "total_delete_requests" %}
        APPROX_QUANTILES(${total_deletes_preaggregated}, 100)[OFFSET(75)]
      {% elsif aggregate_function._parameter_value == "total_list_requests" %}
        APPROX_QUANTILES(${total_lists_preaggregated}, 100)[OFFSET(75)]
      {% elsif aggregate_function._parameter_value == "total_read_requests" %}
        APPROX_QUANTILES(${total_reads_preaggregated}, 100)[OFFSET(75)]
      {% elsif aggregate_function._parameter_value == "total_requests" %}
        APPROX_QUANTILES(${total_requests_preaggregated}, 100)[OFFSET(75)]
      {% elsif aggregate_function._parameter_value == "total_server_error_responses" %}
        APPROX_QUANTILES(${count5xx_preaggregated}, 100)[OFFSET(75)]
      {% elsif aggregate_function._parameter_value == "total_success_responses" %}
        APPROX_QUANTILES(${count2xx_preaggregated}, 100)[OFFSET(75)]
      {% elsif aggregate_function._parameter_value == "total_update_requests" %}
        APPROX_QUANTILES(${total_updates_preaggregated}, 100)[OFFSET(75)]
      {% else %}
        APPROX_QUANTILES(${total_requests_preaggregated}, 100)[OFFSET(75)]
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_data_egress" or aggregate_function._parameter_value == "total_data_ingress" %}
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
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% endif %}
    
      </a>
    ;;
    drill_fields: [bucket_name, location, snapshot_start_date, selected_three_quarter_percentile]
    description: "The 75th percentile (upper quartile) value of the specific metric currently selected in the 'Aggregate Function' parameter. This threshold indicates that 75% of the observed values fall below this number."
  }

  measure: three_quarter_percentile_data_egress {
    group_label: "Data transfer"
    label: "75th percentile data egress"
    type: number
    value_format: "#,##0.00"
    hidden: yes
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalResponseBytes AS FLOAT64), 100)[OFFSET(75)] / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalResponseBytes AS FLOAT64), 100)[OFFSET(75)] / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalResponseBytes AS FLOAT64), 100)[OFFSET(75)] / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        APPROX_QUANTILES(${TABLE}.totalResponseBytes, 100) [OFFSET(75)] / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        APPROX_QUANTILES(${TABLE}.totalResponseBytes, 100)[OFFSET(75)] / (1024)
      {% else %}
        APPROX_QUANTILES(${TABLE}.totalResponseBytes, 100)[OFFSET(75)]
      {% endif %};;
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
    description: "The 75th percentile (upper quartile) volume of data transferred out of Google Cloud Storage (GCS). The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: three_quarter_percentile_data_ingress {
    group_label: "Data transfer"
    label: "75th percentile data ingress"
    type: number
    value_format: "#,##0.00"
    hidden: yes
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalRequestBytes AS FLOAT64), 100)[OFFSET(75)] / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalRequestBytes AS FLOAT64), 100)[OFFSET(75)] / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        APPROX_QUANTILES(CAST(${TABLE}.totalRequestBytes AS FLOAT64), 100)[OFFSET(75)] / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        APPROX_QUANTILES(${TABLE}.totalRequestBytes, 100) [OFFSET(75)] / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        APPROX_QUANTILES(${TABLE}.totalRequestBytes, 100)[OFFSET(75)] / (1024)
      {% else %}
        APPROX_QUANTILES(${TABLE}.totalRequestBytes, 100)[OFFSET(75)]
      {% endif %};;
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
    description: "The 75th percentile (upper quartile) volume of data transferred into Google Cloud Storage (GCS). The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: total_400_error_responses {
    group_label: "Request status"
    label: "Total 400 error responses"
    type: sum
    value_format_name: dynamic_thousands
    sql: ${count400_preaggregated} ;;
    drill_fields: [bucket_name, snapshot_start_date, total_400_error_responses, total_client_error_responses, error_rate]
    link: {
      label: "Daily 400 Bad Request Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_400_error_responses\":\"#F9AB00\"},\"defaults_version\":1}' %}{{ drill_400_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The total count of HTTP responses with a 400 (Bad Request) status code. This indicates that the server could not understand the request due to invalid syntax."
  }

  measure: total_401_error_responses {
    group_label: "Request status"
    label: "Total 401 error responses"
    type: sum
    value_format_name: dynamic_thousands
    sql: ${count401_preaggregated} ;;
    drill_fields: [bucket_name, snapshot_start_date, total_401_error_responses, total_client_error_responses, error_rate]
    link: {
      label: "Daily 401 Unauthorized Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_401_error_responses\":\"#FFB300\"},\"defaults_version\":1}' %}{{ drill_401_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The total count of HTTP responses with a 401 (Unauthorized) status code. This indicates that the request lacked valid authentication credentials for the target resource."
  }

  measure: total_403_error_responses {
    group_label: "Request status"
    label: "Total 403 error responses"
    type: sum
    value_format_name: dynamic_thousands
    sql: ${count403_preaggregated} ;;
    drill_fields: [error_drill*]
    link: {
      label: "Daily 403 Forbidden Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_403_error_responses\":\"#FB8C00\"},\"defaults_version\":1}' %}{{ drill_403_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The total count of HTTP responses with a 403 (Forbidden) status code. This indicates that the server understood the request but refuses to authorize it, typically due to insufficient permissions."
  }

  measure: total_429_error_responses {
    group_label: "Request status"
    label: "Total 429 error responses"
    type: sum
    sql: ${count429_preaggregated} ;;
    drill_fields: [error_drill*]
    link: {
      label: "Latest 100 HTTP 429 Events (Object Events)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.response_status,object_events.error_reason,object_events.request_processing_time&f[object_events.response_status]=429{% if bucket_name._in_query %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['bucket_activity.bucket_name'] | url_encode }}{% endif %}{% if location._in_query %}{% if location._value != blank %}&f[object_events.location]={{ location._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.location'] != blank %}&f[object_events.location]={{ _filters['bucket_activity.location'] | url_encode }}{% endif %}{% if project_attributes.project_id._in_query %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% if snapshot_start_date._in_query %}{% if snapshot_start_date._value != blank %}&f[object_events.request_completion_date]={{ snapshot_start_date._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.snapshot_start_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['bucket_activity.snapshot_start_date'] | url_encode }}{% endif %}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Top 25 Throttled Buckets (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_429_error_responses\":\"#E8710A\"},\"defaults_version\":1}' %}{{ drill_429_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_429_error_responses+desc&limit=25"
    }
    link: {
      label: "Daily 429 Error Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_429_error_responses\":\"#E8710A\"},\"defaults_version\":1}' %}{{ drill_429_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    link: {
      label: "Top 25 Throttled Prefixes (429 Hotspots)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_429_hot_prefixes._link | replace: '&limit=500', '' }}&sorts=bucket_activity__top_prefixes_429_errors.total_errors+desc&limit=25&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The total count of HTTP responses with a 429 (Too Many Requests) status code. This indicates that the client has sent too many requests in a given amount of time (rate limiting)."
    value_format_name: dynamic_thousands
  }

  measure: total_client_error_responses {
    group_label: "Request status"
    label: "Total client error responses"
    type: sum
    sql: ${count4xx_preaggregated} ;;
    drill_fields: [error_drill*]
    link: {
      label: "Latest 100 Client Error Events HTTP 4xx (Object Events)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.response_status,object_events.error_reason,object_events.request_processing_time&f[object_events.response_status]=%3E%3D400%20AND%20%3C500{% if bucket_name._in_query %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['bucket_activity.bucket_name'] | url_encode }}{% endif %}{% if location._in_query %}{% if location._value != blank %}&f[object_events.location]={{ location._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.location'] != blank %}&f[object_events.location]={{ _filters['bucket_activity.location'] | url_encode }}{% endif %}{% if project_attributes.project_id._in_query %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% if snapshot_start_date._in_query %}{% if snapshot_start_date._value != blank %}&f[object_events.request_completion_date]={{ snapshot_start_date._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.snapshot_start_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['bucket_activity.snapshot_start_date'] | url_encode }}{% endif %}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Daily Client Error (4xx) Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_client_error_responses\":\"#F9AB00\"},\"defaults_version\":1}' %}{{ drill_client_errors_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The total count of HTTP responses with a 4xx (Client Error) status code. This category aggregates all client-side issues (e.g., 400, 401, 403, 429), indicating that the request contains bad syntax or cannot be fulfilled."
    value_format_name: dynamic_thousands
  }

  measure: total_client_error_status_requests {
    hidden: yes
    group_label: "Request status"
    type: sum
    label: "Total client error requests by status"
    sql:
      CASE
        WHEN ${client_error_status.client_error_label} = '400' THEN ${count400_preaggregated}
        WHEN ${client_error_status.client_error_label} = '401' THEN ${count401_preaggregated}
        WHEN ${client_error_status.client_error_label} = '403' THEN ${count403_preaggregated}
        WHEN ${client_error_status.client_error_label} = '429' THEN ${count429_preaggregated}
        ELSE 0
      END;;
    drill_fields: [bucket_name, snapshot_start_date, client_error_status.client_error_label, total_client_error_status_requests, total_client_error_responses]
    value_format_name: dynamic_thousands
    description: "Dynamically calculates the total count for a specific 4xx error code based on the 'Client Error Label' dimension. Use this measure when breaking down client errors to see the distinct volume for each status type (e.g., 400, 401, 403, 429)."
  }

  measure: total_data_egress {
    group_label: "Data transfer"
    label: "Total data egress"
    type: sum
    value_format_name: dynamic_thousands_2
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (1024)
      {% else %}
        CAST(${TABLE}.totalResponseBytes AS FLOAT64)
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
    drill_fields: [throughput_drill*]
    link: {
      label: "Bucket-Grouped Cross-Region Egress Share (Bucket Region Activity)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_labels\":{\"bucket_region_activity.selected_measure\":\"Total Requested Region\",\"bucket_totals_summary.selected_measure\":\"Total Bucket Origin\"},\"series_cell_visualizations\":{\"bucket_region_activity.selected_measure\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}},\"bucket_region_activity.traffic_percentage\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E0F7FA\",\"#2BB8CA\"]}},\"bucket_totals_summary.selected_measure\":{\"is_active\":false}},\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_region_activity?fields=bucket_region_activity.bucket_name,project_attributes.project_id,bucket_region_activity.bucket_location,bucket_region_activity.request_location,bucket_region_activity.selected_measure,bucket_region_activity.traffic_percentage,bucket_totals_summary.selected_measure&f[bucket_region_activity.aggregate_function]=total%5E_data%5E_egress{% if bucket_name._in_query %}{% if bucket_name._value != blank %}&f[bucket_region_activity.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.bucket_name'] != blank %}&f[bucket_region_activity.bucket_name]={{ _filters['bucket_activity.bucket_name'] | url_encode }}{% endif %}{% if location._in_query %}{% if location._value != blank %}&f[bucket_region_activity.bucket_location]={{ location._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.location'] != blank %}&f[bucket_region_activity.bucket_location]={{ _filters['bucket_activity.location'] | url_encode }}{% endif %}{% if project_attributes.project_id._in_query %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% if snapshot_start_date._in_query %}{% if snapshot_start_date._value != blank %}&f[bucket_region_activity.snapshot_start_date]={{ snapshot_start_date._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.snapshot_start_date'] != blank %}&f[bucket_region_activity.snapshot_start_date]={{ _filters['bucket_activity.snapshot_start_date'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_totals_summary.selected_measure+desc,bucket_region_activity.bucket_name+asc,bucket_region_activity.traffic_percentage+desc&limit=100"
    }
    link: {
      label: "Top 25 Buckets by Egress (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_data_egress\":\"#1A73E8\"},\"y_axes\":[{\"label\":\"Total Data Egress (' | append: throughput_size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"bucket_activity.total_data_egress\",\"id\":\"bucket_activity.total_data_egress\",\"name\":\"Total Data Egress\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_egress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_data_egress+desc&limit=25"
    }
    link: {
      label: "Daily Ingress vs Egress (Dual Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"y_axes\":[{\"label\":\"Data Egress\",\"orientation\":\"left\",\"series\":[{\"id\":\"bucket_activity.total_data_egress\",\"name\":\"Total data egress\",\"axisId\":\"bucket_activity.total_data_egress\"}],\"showLabels\":true,\"showValues\":true},{\"label\":\"Data Ingress\",\"orientation\":\"right\",\"series\":[{\"id\":\"bucket_activity.total_data_ingress\",\"name\":\"Total data ingress\",\"axisId\":\"bucket_activity.total_data_ingress\"}],\"showLabels\":true,\"showValues\":true}],\"series_colors\":{\"bucket_activity.total_data_ingress\":\"#7CB342\",\"bucket_activity.total_data_egress\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_egress_vs_ingress_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    link: {
      label: "Top 25 Egress Prefixes"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_egress_hot_prefixes._link | replace: '&limit=500', '' }}&sorts=bucket_activity__top_prefixes_response_bytes.total_egress_data+desc&limit=25&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The total volume of data transferred out of Google Cloud Storage (GCS) to clients or other destinations. The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: total_data_ingress {
    group_label: "Data transfer"
    label: "Total data ingress"
    type: sum
    value_format_name: dynamic_thousands_2
    sql:
      {% if throughput_size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.totalRequestBytes / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        ${TABLE}.totalRequestBytes / (1024)
      {% else %}
        ${TABLE}.totalRequestBytes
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
    drill_fields: [throughput_drill*]
    link: {
      label: "Top 25 Buckets by Ingress (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_data_ingress\":\"#7CB342\"},\"y_axes\":[{\"label\":\"Total Data Ingress (' | append: throughput_size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"bucket_activity.total_data_ingress\",\"id\":\"bucket_activity.total_data_ingress\",\"name\":\"Total Data Ingress\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_ingress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_data_ingress+desc&limit=25"
    }
    link: {
      label: "Daily Ingress vs Egress (Dual Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"y_axes\":[{\"label\":\"Data Egress\",\"orientation\":\"left\",\"series\":[{\"id\":\"bucket_activity.total_data_egress\",\"name\":\"Total data egress\",\"axisId\":\"bucket_activity.total_data_egress\"}],\"showLabels\":true,\"showValues\":true},{\"label\":\"Data Ingress\",\"orientation\":\"right\",\"series\":[{\"id\":\"bucket_activity.total_data_ingress\",\"name\":\"Total data ingress\",\"axisId\":\"bucket_activity.total_data_ingress\"}],\"showLabels\":true,\"showValues\":true}],\"series_colors\":{\"bucket_activity.total_data_ingress\":\"#7CB342\",\"bucket_activity.total_data_egress\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_egress_vs_ingress_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    link: {
      label: "Top 25 Ingress Prefixes"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_ingress_hot_prefixes._link | replace: '&limit=500', '' }}&sorts=bucket_activity__top_prefixes_request_bytes.total_ingress_data+desc&limit=25&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Bucket-Grouped Cross-Region Ingress Share (Bucket Region Activity)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_labels\":{\"bucket_region_activity.selected_measure\":\"Total Requested Region\",\"bucket_totals_summary.selected_measure\":\"Total Bucket Origin\"},\"series_cell_visualizations\":{\"bucket_region_activity.selected_measure\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}},\"bucket_region_activity.traffic_percentage\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E0F7FA\",\"#2BB8CA\"]}},\"bucket_totals_summary.selected_measure\":{\"is_active\":false}},\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_region_activity?fields=bucket_region_activity.bucket_name,project_attributes.project_id,bucket_region_activity.bucket_location,bucket_region_activity.request_location,bucket_region_activity.selected_measure,bucket_region_activity.traffic_percentage,bucket_totals_summary.selected_measure&f[bucket_region_activity.aggregate_function]=total%5E_data%5E_ingress{% if bucket_name._in_query %}{% if bucket_name._value != blank %}&f[bucket_region_activity.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.bucket_name'] != blank %}&f[bucket_region_activity.bucket_name]={{ _filters['bucket_activity.bucket_name'] | url_encode }}{% endif %}{% if location._in_query %}{% if location._value != blank %}&f[bucket_region_activity.bucket_location]={{ location._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.location'] != blank %}&f[bucket_region_activity.bucket_location]={{ _filters['bucket_activity.location'] | url_encode }}{% endif %}{% if project_attributes.project_id._in_query %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% if snapshot_start_date._in_query %}{% if snapshot_start_date._value != blank %}&f[bucket_region_activity.snapshot_start_date]={{ snapshot_start_date._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.snapshot_start_date'] != blank %}&f[bucket_region_activity.snapshot_start_date]={{ _filters['bucket_activity.snapshot_start_date'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_totals_summary.selected_measure+desc,bucket_region_activity.bucket_name+asc,bucket_region_activity.traffic_percentage+desc&limit=100"
    }
    description: "The total volume of data uploaded or transferred into Google Cloud Storage (GCS). The unit scales dynamically based on the 'Throughput Size Unit' parameter."
  }

  measure: total_delete_requests {
    value_format_name: decimal_0
    group_label: "Operations"
    label: "Total delete requests"
    type: sum
    sql: ${total_deletes_preaggregated} ;;
    drill_fields: [operations_drill*]
    link: {
      label: "Daily Delete Requests Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_delete_requests\":\"#EA4335\"},\"defaults_version\":1}' %}{{ drill_deletes_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The total count of HTTP requests made using the DELETE method. This metric specifically tracks object-level deletion requests only."
  }

  measure: total_errors {
    group_label: "Request status"
    label: "Total errors"
    type: number
    sql: ${total_client_error_responses} + ${total_server_error_responses};;
    drill_fields: [error_drill*]
    link: {
      label: "Latest 100 Failed Events HTTP >= 400 (Object Events)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.response_status,object_events.error_reason,object_events.request_processing_time&f[object_events.is_error_request]=Yes{% if bucket_name._in_query %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['bucket_activity.bucket_name'] | url_encode }}{% endif %}{% if location._in_query %}{% if location._value != blank %}&f[object_events.location]={{ location._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.location'] != blank %}&f[object_events.location]={{ _filters['bucket_activity.location'] | url_encode }}{% endif %}{% if project_attributes.project_id._in_query %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% if snapshot_start_date._in_query %}{% if snapshot_start_date._value != blank %}&f[object_events.request_completion_date]={{ snapshot_start_date._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.snapshot_start_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['bucket_activity.snapshot_start_date'] | url_encode }}{% endif %}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Top 25 Buckets by Total Errors (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_errors\":\"#EA4335\"},\"defaults_version\":1}' %}{{ drill_errors_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_errors+desc&limit=25"
    }
    link: {
      label: "Daily Error Breakdown: 429 vs 403 vs 5xx (Stacked Column)"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"stacking\":\"normal\",\"show_totals_labels\":true,\"series_colors\":{\"bucket_activity.total_429_error_responses\":\"#E8710A\",\"bucket_activity.total_403_error_responses\":\"#F9AB00\",\"bucket_activity.total_server_error_responses\":\"#EA4335\"},\"defaults_version\":1}' %}{{ drill_error_breakdown_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The aggregate count of all failed HTTP requests, combining both Client Errors (4xx) and Server Errors (5xx). This metric provides a comprehensive total of all object-level request failures."
    value_format_name: dynamic_thousands
  }

  measure: total_list_requests {
    value_format_name: decimal_0
    group_label: "Operations"
    label: "Total list requests"
    type: sum
    sql: ${total_lists_preaggregated} ;;
    drill_fields: [operations_drill*]
    link: {
      label: "Daily List Requests Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_list_requests\":\"#F9AB00\"},\"defaults_version\":1}' %}{{ drill_lists_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The total count of requests made to list the objects and prefixes within a bucket. This metric corresponds specifically to the 'storage.objects.list' operation."
  }

  measure: total_read_requests {
    group_label: "Operations"
    label: "Total read requests"
    type: sum
    sql: ${total_reads_preaggregated} ;;
    drill_fields: [operations_drill*]
    link: {
      label: "Daily Read Requests Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_read_requests\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_reads_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The total count of requests made to read or download the actual data contents of an object. This metric corresponds specifically to the 'storage.objects.get' operation."
    value_format_name: dynamic_thousands
  }

  measure: total_requests {
    group_label: "Traffic overview"
    label: "Total requests"
    type: sum
    sql: ${total_requests_preaggregated} ;;
    drill_fields: [operations_drill*]
    link: {
      label: "Latest 100 Object Events (Object Events)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.response_status,object_events.error_reason,object_events.request_processing_time&sorts=object_events.request_completion_time+desc&limit=100{% if bucket_name._in_query %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['bucket_activity.bucket_name'] | url_encode }}{% endif %}{% if location._in_query %}{% if location._value != blank %}&f[object_events.location]={{ location._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.location'] != blank %}&f[object_events.location]={{ _filters['bucket_activity.location'] | url_encode }}{% endif %}{% if project_attributes.project_id._in_query %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% if snapshot_start_date._in_query %}{% if snapshot_start_date._value != blank %}&f[object_events.request_completion_date]={{ snapshot_start_date._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.snapshot_start_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['bucket_activity.snapshot_start_date'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Top 25 Buckets by Requests (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_requests\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_requests_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_requests+desc&limit=25"
    }
    link: {
      label: "Daily Request Mix: Read/Update/Delete/List (Stacked Area)"
      url: "{% assign vis_config = '{\"type\":\"looker_area\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"stacking\":\"normal\",\"series_colors\":{\"bucket_activity.total_read_requests\":\"#1A73E8\",\"bucket_activity.total_update_requests\":\"#7CB342\",\"bucket_activity.total_delete_requests\":\"#EA4335\",\"bucket_activity.total_list_requests\":\"#F9AB00\"},\"defaults_version\":1}' %}{{ drill_request_mix_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    link: {
      label: "Top 25 Highest-Operation Prefixes"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_requests_hot_prefixes._link | replace: '&limit=500', '' }}&sorts=bucket_activity__top_prefixes_highest_operations.total_operations+desc&limit=25&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "Grand total of all HTTP requests received by Google Cloud Storage (GCS) for the monitored resources, regardless the operation type (e.g., GET, PUT; POST, DELETE, or LIST)"
    value_format_name: dynamic_thousands
  }

  measure: total_requests_per_status {
    hidden: yes
    group_label: "Request status"
    label: "Total requests per status"
    type: sum
    sql:
      CASE
        WHEN ${status_values.status_label} = '2xx' THEN ${count2xx_preaggregated}
        WHEN ${status_values.status_label} = '4xx' THEN ${count4xx_preaggregated}
        WHEN ${status_values.status_label} = '5xx' THEN ${count5xx_preaggregated}
        ELSE 0
      END;;
    drill_fields: [bucket_name, snapshot_start_date, status_values.status_label, total_requests_per_status, total_requests]
    value_format_name: dynamic_thousands
    description: "A measure that calculates the total request count corresponding to the specific HTTP status category (2xx Success, 4xx Client Error, or 5xx Server Error) currently being viewed in the 'Status' dimension."
  }

  measure: total_server_error_responses {
    group_label: "Request status"
    label: "Total server error responses"
    type: sum
    sql: ${count5xx_preaggregated} ;;
    value_format_name: dynamic_thousands
    drill_fields: [error_drill*]
    link: {
      label: "Latest 100 Server Error Events HTTP >= 500 (Object Events)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.response_status,object_events.request_host,object_events.request_processing_time&f[object_events.response_status]=%3E%3D500{% if bucket_name._in_query %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['bucket_activity.bucket_name'] | url_encode }}{% endif %}{% if location._in_query %}{% if location._value != blank %}&f[object_events.location]={{ location._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.location'] != blank %}&f[object_events.location]={{ _filters['bucket_activity.location'] | url_encode }}{% endif %}{% if project_attributes.project_id._in_query %}{% if project_attributes.project_id._value != blank %}&f[project_attributes.project_id]={{ project_attributes.project_id._value | url_encode }}{% endif %}{% elsif _filters['project_attributes.project_id'] != blank %}&f[project_attributes.project_id]={{ _filters['project_attributes.project_id'] | url_encode }}{% endif %}{% if snapshot_start_date._in_query %}{% if snapshot_start_date._value != blank %}&f[object_events.request_completion_date]={{ snapshot_start_date._value | url_encode }}{% endif %}{% elsif _filters['bucket_activity.snapshot_start_date'] != blank %}&f[object_events.request_completion_date]={{ _filters['bucket_activity.snapshot_start_date'] | url_encode }}{% endif %}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Daily Server Error (5xx) Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_server_error_responses\":\"#EA4335\"},\"defaults_version\":1}' %}{{ drill_server_errors_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The total count of HTTP responses with a 5xx status code (Server Error). This indicates that Google Cloud Storage failed to fulfill an apparently valid request due to an internal error."
  }

  measure: total_success_responses {
    group_label: "Request status"
    label: "Total success responses"
    type: sum
    sql: ${count2xx_preaggregated} ;;
    drill_fields: [success_drill*]
    value_format_name: dynamic_thousands
    link: {
      label: "Daily Successful Responses (2xx) Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_success_responses\":\"#7CB342\"},\"defaults_version\":1}' %}{{ drill_success_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The total count of HTTP responses with a 2xx status code (Success). This indicates that the request was successfully received, understood, and accepted by Google Cloud Storage."
  }

  measure: total_update_requests {
    value_format_name: decimal_0
    group_label: "Operations"
    label: "Total update requests"
    type: sum
    sql: ${total_updates_preaggregated} ;;
    drill_fields: [operations_drill*]
    link: {
      label: "Daily Update Requests Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_update_requests\":\"#7CB342\"},\"defaults_version\":1}' %}{{ drill_updates_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The total count of requests made to modify or overwrite an existing object's data or metadata. This metric primarily corresponds to the 'storage.objects.update' and 'storage.objects.patch' operations."
  }

  measure: total_write_requests {
    value_format_name: decimal_0
    group_label: "Operations"
    label: "Total write requests"
    type: sum
    sql: ${total_writes_preaggregated} ;;
    drill_fields: [operations_drill*]
    link: {
      label: "Daily Write Requests Trend (Line Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_line\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":false,\"legend_position\":\"center\",\"series_colors\":{\"bucket_activity.total_write_requests\":\"#2BB8CA\"},\"defaults_version\":1}' %}{{ drill_writes_over_time._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.snapshot_start_date+asc&limit=90"
    }
    description: "The total count of requests made to upload or create a new object. This metric primarily corresponds to the 'storage.objects.insert' operation."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Period over Period (PoP) Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: error_rate_current {
    group_label: "Period-over-Period"
    label: "Error rate (current period)"
    type: number
    value_format_name: percent_2
    sql:
      (${total_client_error_responses_current} + ${total_server_error_responses_current})
      / NULLIF(${total_requests_current}, 0) ;;
    drill_fields: [pop_error_rate_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous Error Rate by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.error_rate_current\":\"#EA4335\",\"bucket_activity.error_rate_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_error_rate_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.error_rate_current+desc&limit=15"
    }
    description: "The percentage of requests that failed during the selected analysis date range. This metric represents the 'Current' value in Period-over-Period comparisons."
  }

  measure: error_rate_pop_change {
    group_label: "Period-over-Period"
    label: "Error rate (PoP change)"
    type: number
    value_format_name: percent_2

    sql:
      {% if analysis_date_filter._is_filtered %}
        SAFE_DIVIDE(
          (${error_rate_current} - ${error_rate_previous}),
          ${error_rate_previous}
        )
      {% else %}
        0
      {% endif %} ;;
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
    drill_fields: [pop_error_rate_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous Error Rate by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.error_rate_current\":\"#EA4335\",\"bucket_activity.error_rate_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_error_rate_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.error_rate_current+desc&limit=15"
    }
    description: "The relative percentage change in the Error Rate compared to the previous period. A positive value indicates the error rate has increased (worsened), while a negative value indicates it has decreased (improved)."
  }

  measure: error_rate_previous {
    group_label: "Period-over-Period"
    label: "Error rate (previous period)"
    type: number
    value_format_name: percent_2
    sql:
      (${total_client_error_responses_previous} + ${total_server_error_responses_previous})
      / NULLIF(${total_requests_previous}, 0) ;;
    drill_fields: [pop_error_rate_drill*]
    description: "The percentage of requests that failed during the comparison period immediately preceding the selected date range. This serves as the baseline for the Period-over-Period (PoP) analysis."
  }

  measure: total_429_error_responses_current {
    group_label: "Period-over-Period"
    label: "Total 429 error responses (current period)"
    type: sum
    sql:
      {% if analysis_date_filter._is_filtered %}
        CASE WHEN
          {% condition analysis_date_filter %} ${snapshot_start_raw} {% endcondition %}
        THEN ${count429_preaggregated}
        ELSE 0
        END
      {% else %}
        ${count429_preaggregated}
      {% endif %} ;;
    drill_fields: [pop_429_drill*]
    value_format_name: dynamic_thousands
    link: {
      label: "PoP Comparison: Current vs Previous 429 Errors by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_429_error_responses_current\":\"#E8710A\",\"bucket_activity.total_429_error_responses_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_429_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_429_error_responses_current+desc&limit=15"
    }
    description: "The total number of 429 (Too Many Requests) errors aggregated strictly within the selected analysis period. Used primarily for comparing current performance against a prior timeframe."
  }

  measure: total_429_error_responses_pop_change {
    group_label: "Period-over-Period"
    label: "Total 429 error responses (PoP change)"
    type: number
    sql:
      {% if analysis_date_filter._is_filtered %}
        SAFE_DIVIDE(
          (${total_429_error_responses_current} - ${total_429_error_responses_previous}),
          ${total_429_error_responses_previous}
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
    drill_fields: [pop_429_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous 429 Errors by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_429_error_responses_current\":\"#E8710A\",\"bucket_activity.total_429_error_responses_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_429_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_429_error_responses_current+desc&limit=15"
    }
    description: "The percentage change in 429 (Too Many Requests) errors compared to the previous period. A positive value indicates an increase in rate-limiting incidents."
  }

  measure: total_429_error_responses_previous {
    group_label: "Period-over-Period"
    label: "Total 429 error responses (previous period)"
    type: sum
    sql:
      {% if analysis_date_filter._is_filtered %}
        CASE WHEN
          ${snapshot_start_raw} >=
            TIMESTAMP_SUB({% date_start analysis_date_filter %},
            INTERVAL TIMESTAMP_DIFF({% date_end analysis_date_filter %}, {% date_start analysis_date_filter %}, SECOND) SECOND)
          AND
          ${snapshot_start_raw} < {% date_start analysis_date_filter %}
        THEN ${count429_preaggregated}
        ELSE 0
        END
      {% else %}
        NULL
      {% endif %} ;;
    drill_fields: [pop_429_drill*]
    value_format_name: dynamic_thousands
    description: "The total number of 429 (Too Many Requests) errors aggregated during the timeframe immediately preceding the selected analysis period. This serves as the historical baseline for comparing current rate-limiting trends."
  }

  measure: total_client_error_responses_current {
    group_label: "Period-over-Period"
    label: "Total client error responses (current period)"
    type: sum
    sql:
      {% if analysis_date_filter._is_filtered %}
        CASE WHEN
          {% condition analysis_date_filter %} ${snapshot_start_raw} {% endcondition %}
        THEN ${count4xx_preaggregated}
        ELSE 0
        END
      {% else %}
        ${count4xx_preaggregated}
      {% endif %} ;;
    drill_fields: [pop_client_errors_drill*]
    value_format_name: dynamic_thousands
    link: {
      label: "PoP Comparison: Current vs Previous Client Errors (4xx) by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_client_error_responses_current\":\"#F9AB00\",\"bucket_activity.total_client_error_responses_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_client_errors_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_client_error_responses_current+desc&limit=15"
    }
    description: "The total number of 4xx (Client Error) responses aggregated strictly within the selected analysis period. Used primarily for comparing current performance against a prior timeframe."
  }

  measure: total_client_error_responses_pop_change {
    group_label: "Period-over-Period"
    label: "Total client error responses (PoP change)"
    type: number
    sql:
      {% if analysis_date_filter._is_filtered %}
        SAFE_DIVIDE(
          (${total_client_error_responses_current} - ${total_client_error_responses_previous}),
          ${total_client_error_responses_previous}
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
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_client_error_responses_current\":\"#F9AB00\",\"bucket_activity.total_client_error_responses_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_client_errors_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_client_error_responses_current+desc&limit=15"
    }
    description: "The percentage change in 4xx (Client Error) responses compared to the previous period. A positive value indicates an increasing trend in client-side issues (e.g., bad requests, authorization failures)."
  }

  measure: total_client_error_responses_previous {
    group_label: "Period-over-Period"
    label: "Total client error responses (previous period)"
    type: sum
    sql:
      {% if analysis_date_filter._is_filtered %}
        CASE WHEN
          ${snapshot_start_raw} >=
            TIMESTAMP_SUB({% date_start analysis_date_filter %},
            INTERVAL TIMESTAMP_DIFF({% date_end analysis_date_filter %}, {% date_start analysis_date_filter %}, SECOND) SECOND)
          AND
          ${snapshot_start_raw} < {% date_start analysis_date_filter %}
        THEN ${count4xx_preaggregated}
        ELSE 0
        END
      {% else %}
        NULL
      {% endif %} ;;
    drill_fields: [pop_client_errors_drill*]
    value_format_name: dynamic_thousands
    description: "The total number of 4xx (Client Error) responses aggregated during the timeframe immediately preceding the selected analysis period. This serves as the historical baseline for comparing current client-side error trends."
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
            CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 5))
          {% elsif throughput_size_unit._parameter_value == "TiB" %}
            CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 4))
          {% elsif throughput_size_unit._parameter_value == "GiB" %}
            CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 3))
          {% elsif throughput_size_unit._parameter_value == "MiB" %}
            CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 2))
          {% elsif throughput_size_unit._parameter_value == "KiB" %}
            CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (1024)
          {% else %}
            CAST(${TABLE}.totalResponseBytes AS FLOAT64)
          {% endif %}
        ELSE 0
        END
      {% else %}
        {% if throughput_size_unit._parameter_value == "PiB" %}
          CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 5))
        {% elsif throughput_size_unit._parameter_value == "TiB" %}
          CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 4))
        {% elsif throughput_size_unit._parameter_value == "GiB" %}
          CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 3))
        {% elsif throughput_size_unit._parameter_value == "MiB" %}
          CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 2))
        {% elsif throughput_size_unit._parameter_value == "KiB" %}
          CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (1024)
        {% else %}
          CAST(${TABLE}.totalResponseBytes AS FLOAT64)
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
      label: "PoP Comparison: Current vs Previous Data Egress by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_data_egress_current\":\"#1A73E8\",\"bucket_activity.total_data_egress_previous\":\"#9FA8DA\"},\"y_axes\":[{\"label\":\"Total Data Egress (' | append: throughput_size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"bucket_activity.total_data_egress_current\",\"id\":\"bucket_activity.total_data_egress_current\",\"name\":\"Current Period\"},{\"axisId\":\"bucket_activity.total_data_egress_previous\",\"id\":\"bucket_activity.total_data_egress_previous\",\"name\":\"Previous Period\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_pop_egress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_data_egress_current+desc&limit=15"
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
      label: "PoP Comparison: Current vs Previous Data Egress by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_data_egress_current\":\"#1A73E8\",\"bucket_activity.total_data_egress_previous\":\"#9FA8DA\"},\"y_axes\":[{\"label\":\"Total Data Egress (' | append: throughput_size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"bucket_activity.total_data_egress_current\",\"id\":\"bucket_activity.total_data_egress_current\",\"name\":\"Current Period\"},{\"axisId\":\"bucket_activity.total_data_egress_previous\",\"id\":\"bucket_activity.total_data_egress_previous\",\"name\":\"Previous Period\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_pop_egress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_data_egress_current+desc&limit=15"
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
          TIMESTAMP_SUB({% date_start analysis_date_filter %},
          INTERVAL TIMESTAMP_DIFF({% date_end analysis_date_filter %}, {% date_start analysis_date_filter %}, SECOND) SECOND)
        AND
        ${snapshot_start_raw} < {% date_start analysis_date_filter %}
      THEN
        {% if throughput_size_unit._parameter_value == "PiB" %}
          CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 5))
        {% elsif throughput_size_unit._parameter_value == "TiB" %}
          CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 4))
        {% elsif throughput_size_unit._parameter_value == "GiB" %}
          CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 3))
        {% elsif throughput_size_unit._parameter_value == "MiB" %}
          CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (POW(1024, 2))
        {% elsif throughput_size_unit._parameter_value == "KiB" %}
          CAST(${TABLE}.totalResponseBytes AS FLOAT64) / (1024)
        {% else %}
          CAST(${TABLE}.totalResponseBytes AS FLOAT64)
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
          CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 5))
        {% elsif throughput_size_unit._parameter_value == "TiB" %}
          CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 4))
        {% elsif throughput_size_unit._parameter_value == "GiB" %}
          CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 3))
        {% elsif throughput_size_unit._parameter_value == "MiB" %}
          CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 2))
        {% elsif throughput_size_unit._parameter_value == "KiB" %}
          CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (1024)
        {% else %}
          CAST(${TABLE}.totalRequestBytes AS FLOAT64)
        {% endif %}
      ELSE 0
      END
    {% else %}
      {% if throughput_size_unit._parameter_value == "PiB" %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 5))
      {% elsif throughput_size_unit._parameter_value == "TiB" %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 4))
      {% elsif throughput_size_unit._parameter_value == "GiB" %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 3))
      {% elsif throughput_size_unit._parameter_value == "MiB" %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 2))
      {% elsif throughput_size_unit._parameter_value == "KiB" %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (1024)
      {% else %}
        CAST(${TABLE}.totalRequestBytes AS FLOAT64)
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
      label: "PoP Comparison: Current vs Previous Data Ingress by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_data_ingress_current\":\"#7CB342\",\"bucket_activity.total_data_ingress_previous\":\"#9FA8DA\"},\"y_axes\":[{\"label\":\"Total Data Ingress (' | append: throughput_size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"bucket_activity.total_data_ingress_current\",\"id\":\"bucket_activity.total_data_ingress_current\",\"name\":\"Current Period\"},{\"axisId\":\"bucket_activity.total_data_ingress_previous\",\"id\":\"bucket_activity.total_data_ingress_previous\",\"name\":\"Previous Period\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_pop_ingress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_data_ingress_current+desc&limit=15"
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
      label: "PoP Comparison: Current vs Previous Data Ingress by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_data_ingress_current\":\"#7CB342\",\"bucket_activity.total_data_ingress_previous\":\"#9FA8DA\"},\"y_axes\":[{\"label\":\"Total Data Ingress (' | append: throughput_size_unit._parameter_value | append: ')\",\"orientation\":\"bottom\",\"series\":[{\"axisId\":\"bucket_activity.total_data_ingress_current\",\"id\":\"bucket_activity.total_data_ingress_current\",\"name\":\"Current Period\"},{\"axisId\":\"bucket_activity.total_data_ingress_previous\",\"id\":\"bucket_activity.total_data_ingress_previous\",\"name\":\"Previous Period\"}],\"showLabels\":true,\"showValues\":true,\"unpinAxis\":false,\"type\":\"linear\"}],\"defaults_version\":1}' %}{{ drill_pop_ingress_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_data_ingress_current+desc&limit=15"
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
              TIMESTAMP_SUB({% date_start analysis_date_filter %},
              INTERVAL TIMESTAMP_DIFF({% date_end analysis_date_filter %}, {% date_start analysis_date_filter %}, SECOND) SECOND)
            AND
            ${snapshot_start_raw} < {% date_start analysis_date_filter %}
          THEN
            {% if throughput_size_unit._parameter_value == "PiB" %}
              CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 5))
            {% elsif throughput_size_unit._parameter_value == "TiB" %}
              CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 4))
            {% elsif throughput_size_unit._parameter_value == "GiB" %}
              CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 3))
            {% elsif throughput_size_unit._parameter_value == "MiB" %}
              CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (POW(1024, 2))
            {% elsif throughput_size_unit._parameter_value == "KiB" %}
              CAST(${TABLE}.totalRequestBytes AS FLOAT64) / (1024)
            {% else %}
              CAST(${TABLE}.totalRequestBytes AS FLOAT64)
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

  measure: total_read_requests_current {
    group_label: "Period-over-Period"
    label: "Total read requests (current period)"
    type: sum
    sql:
    {% if analysis_date_filter._is_filtered %}
      CASE WHEN
        {% condition analysis_date_filter %} ${snapshot_start_raw} {% endcondition %}
      THEN ${total_reads_preaggregated}
      ELSE 0
      END
    {% else %}
      ${total_reads_preaggregated}
    {% endif %} ;;
    drill_fields: [pop_read_requests_drill*]
    value_format_name: dynamic_thousands
    link: {
      label: "PoP Comparison: Current vs Previous Read Requests by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_read_requests_current\":\"#1A73E8\",\"bucket_activity.total_read_requests_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_read_requests_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_read_requests_current+desc&limit=15"
    }
    description: "The total count of object read requests (storage.objects.get) that occurred specifically within the selected analysis period."
  }

  measure: total_read_requests_pop_change {
    group_label: "Period-over-Period"
    label: "Total read requests (PoP change)"
    type: number
    sql:
    {% if analysis_date_filter._is_filtered %}
      SAFE_DIVIDE(
        (${total_read_requests_current} - ${total_read_requests_previous}),
        ${total_read_requests_previous}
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
    drill_fields: [pop_read_requests_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous Read Requests by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_read_requests_current\":\"#1A73E8\",\"bucket_activity.total_read_requests_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_read_requests_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_read_requests_current+desc&limit=15"
    }
    description: "The percentage change in the volume of object read requests compared to the previous period. A positive value indicates an increase in read operations (storage.objects.get) relative to the prior timeframe."
  }

  measure: total_read_requests_previous {
    group_label: "Period-over-Period"
    label: "Total read requests (previous period)"
    type: sum
    sql:
    {% if analysis_date_filter._is_filtered %}
      CASE WHEN
        ${snapshot_start_raw} >=
          TIMESTAMP_SUB({% date_start analysis_date_filter %},
          INTERVAL TIMESTAMP_DIFF({% date_end analysis_date_filter %}, {% date_start analysis_date_filter %}, SECOND) SECOND)
        AND
        ${snapshot_start_raw} < {% date_start analysis_date_filter %}
      THEN ${total_reads_preaggregated}
      ELSE 0
      END
    {% else %}
      NULL
    {% endif %} ;;
    drill_fields: [pop_read_requests_drill*]
    value_format_name: dynamic_thousands
    description: "The total count of object read requests (storage.objects.get) that occurred during the timeframe immediately preceding the selected analysis period. This serves as the historical baseline for comparing current read access trends."
  }

  measure: total_requests_current {
    group_label: "Period-over-Period"
    label: "Total requests (current period)"
    type: sum
    sql:
      {% if analysis_date_filter._is_filtered %}
        CASE WHEN
          {% condition analysis_date_filter %} ${snapshot_start_raw} {% endcondition %}
        THEN ${total_requests_preaggregated}
        ELSE 0
        END
      {% else %}
        ${total_requests_preaggregated}
      {% endif %} ;;
    drill_fields: [pop_requests_drill*]
    value_format_name: dynamic_thousands
    link: {
      label: "PoP Comparison: Current vs Previous Total Requests by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_requests_current\":\"#1A73E8\",\"bucket_activity.total_requests_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_requests_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_requests_current+desc&limit=15"
    }
    description: "The total count of all HTTP requests received by Google Cloud Storage (GCS) specifically within the selected analysis period. This includes all operation types (e.g., GET, PUT, POST, DELETE, LIST)."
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
    drill_fields: [pop_requests_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous Total Requests by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_requests_current\":\"#1A73E8\",\"bucket_activity.total_requests_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_requests_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_requests_current+desc&limit=15"
    }
    description: "The percentage change in the total volume of HTTP requests compared to the previous period. A positive value indicates an overall increase in traffic to the monitored resources relative to the prior timeframe."
  }

  measure: total_requests_previous {
    group_label: "Period-over-Period"
    label: "Total requests (previous period)"
    type: sum
    sql:
    {% if analysis_date_filter._is_filtered %}
      CASE WHEN
        ${snapshot_start_raw} >=
          TIMESTAMP_SUB({% date_start analysis_date_filter %},
          INTERVAL TIMESTAMP_DIFF({% date_end analysis_date_filter %}, {% date_start analysis_date_filter %}, SECOND) SECOND)
        AND
        ${snapshot_start_raw} < {% date_start analysis_date_filter %}
      THEN ${total_requests_preaggregated}
      ELSE 0
      END
    {% else %}
      NULL
    {% endif %} ;;
    drill_fields: [pop_requests_drill*]
    value_format_name: dynamic_thousands
    description: "The total count of all HTTP requests received during the timeframe immediately preceding the selected analysis period. This serves as the historical baseline for comparing overall traffic volume trends."
  }

  measure: total_server_error_responses_current {
    group_label: "Period-over-Period"
    label: "Total server error responses (current period)"
    type: sum
    sql:
      {% if analysis_date_filter._is_filtered %}
        CASE WHEN
          {% condition analysis_date_filter %} ${snapshot_start_raw} {% endcondition %}
        THEN ${count5xx_preaggregated}
        ELSE 0
        END
      {% else %}
        ${count5xx_preaggregated}
      {% endif %} ;;
    drill_fields: [pop_server_errors_drill*]
    value_format_name: dynamic_thousands
    link: {
      label: "PoP Comparison: Current vs Previous Server Errors (5xx) by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_server_error_responses_current\":\"#EA4335\",\"bucket_activity.total_server_error_responses_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_server_errors_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_server_error_responses_current+desc&limit=15"
    }
    description: "The total count of server errors (5xx status codes) recorded specifically within the selected analysis period. These indicate internal failures within Google Cloud Storage rather than client-side issues."
  }

  measure: total_server_error_responses_pop_change {
    group_label: "Period-over-Period"
    label: "Total server error responses (PoP change)"
    type: number
    sql:
      {% if analysis_date_filter._is_filtered %}
        SAFE_DIVIDE(
          (${total_server_error_responses_current} - ${total_server_error_responses_previous}),
          ${total_server_error_responses_previous}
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
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_server_error_responses_current\":\"#EA4335\",\"bucket_activity.total_server_error_responses_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_server_errors_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_server_error_responses_current+desc&limit=15"
    }
    description: "The percentage change in the volume of server error responses (5xx) compared to the previous period. A positive value indicates an increase in internal service failures relative to the prior timeframe."
  }

  measure: total_server_error_responses_previous {
    group_label: "Period-over-Period"
    label: "Total server error responses (previous period)"
    type: sum
    sql:
      {% if analysis_date_filter._is_filtered %}
        CASE WHEN
          ${snapshot_start_raw} >=
            TIMESTAMP_SUB({% date_start analysis_date_filter %},
            INTERVAL TIMESTAMP_DIFF({% date_end analysis_date_filter %}, {% date_start analysis_date_filter %}, SECOND) SECOND)
          AND
          ${snapshot_start_raw} < {% date_start analysis_date_filter %}
        THEN ${count5xx_preaggregated}
        ELSE 0
        END
      {% else %}
        NULL
      {% endif %} ;;
    drill_fields: [pop_server_errors_drill*]
    value_format_name: dynamic_thousands
    description: "The total count of server error responses (5xx status codes) recorded during the timeframe immediately preceding the selected analysis period. This serves as the historical baseline for comparing service stability trends."
  }

  measure: total_success_responses_current {
    group_label: "Period-over-Period"
    label: "Total success responses (current period)"
    type: sum
    sql:
      {% if analysis_date_filter._is_filtered %}
        CASE WHEN
          {% condition analysis_date_filter %} ${snapshot_start_raw} {% endcondition %}
        THEN ${count2xx_preaggregated}
        ELSE 0
        END
      {% else %}
        ${count2xx_preaggregated}
      {% endif %} ;;
    drill_fields: [pop_success_responses_drill*]
    value_format_name: dynamic_thousands
    link: {
      label: "PoP Comparison: Current vs Previous Success Responses (2xx) by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_success_responses_current\":\"#7CB342\",\"bucket_activity.total_success_responses_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_success_responses_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_success_responses_current+desc&limit=15"
    }
    description: "The total count of successful HTTP responses (2xx status codes) recorded specifically within the selected analysis period. This confirms that requests were successfully received and processed by Google Cloud Storage."
  }

  measure: total_success_responses_pop_change {
    group_label: "Period-over-Period"
    label: "Total success responses (PoP change)"
    type: number
    sql:
    {% if analysis_date_filter._is_filtered %}
      SAFE_DIVIDE(
        (${total_success_responses_current} - ${total_success_responses_previous}),
        ${total_success_responses_previous}
      )
    {% else %}
      0
    {% endif %} ;;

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
    drill_fields: [pop_success_responses_drill*]
    link: {
      label: "PoP Comparison: Current vs Previous Success Responses (2xx) by Bucket (Grouped Bar)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"stacking\":\"\",\"series_colors\":{\"bucket_activity.total_success_responses_current\":\"#7CB342\",\"bucket_activity.total_success_responses_previous\":\"#9FA8DA\"},\"defaults_version\":1}' %}{{ drill_pop_success_responses_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_activity.total_success_responses_current+desc&limit=15"
    }
    description: "The percentage change in the volume of successful HTTP responses (2xx) compared to the previous period. A positive value indicates an increase in successfully processed requests relative to the prior timeframe."
  }

  measure: total_success_responses_previous {
    group_label: "Period-over-Period"
    label: "Total success responses (previous period)"
    type: sum
    sql:
    {% if analysis_date_filter._is_filtered %}
      CASE WHEN
        ${snapshot_start_raw} >=
          TIMESTAMP_SUB({% date_start analysis_date_filter %},
          INTERVAL TIMESTAMP_DIFF({% date_end analysis_date_filter %}, {% date_start analysis_date_filter %}, SECOND) SECOND)
        AND
        ${snapshot_start_raw} < {% date_start analysis_date_filter %}
      THEN ${count2xx_preaggregated}
      ELSE 0
      END
    {% else %}
      NULL
    {% endif %} ;;
    drill_fields: [pop_success_responses_drill*]
    value_format_name: dynamic_thousands
    description: "The total count of successful HTTP responses (2xx status codes) recorded during the timeframe immediately preceding the selected analysis period. This serves as the historical baseline for comparing successful traffic volume trends."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Aid Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Aid Period over Period (PoP) Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  # --------------------------------------------------------------------------------------------------------
  # ------------------------------- Filters  -------------------------------------
  # --------------------------------------------------------------------------------------------------------

  filter: analysis_date_filter {
    group_label: "Period-over-Period"
    label: "Snapshot start range"
    type: date
    description: "Select the date range for analysis. The 'Previous Period' measure will automatically calculate based on this duration."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Parameters -------------------------------
  # --------------------------------------------------------------------------------------------------------

  parameter: date_granularity {
    hidden: yes
    type: unquoted
    label: "Date granularity"
    description: "This parameter allows users to specify the desired snapshot start time granularity. The default measure for this parameter is Date and Hour."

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
  # ---------------------------- Measure Parameters -------------------------------
  # --------------------------------------------------------------------------------------------------------

  parameter: aggregate_function {
    hidden: yes
    label: "Selected metric"
    type: unquoted
    allowed_value: {
      label: "Total 400 error responses"
      value: "total_400_error_responses"
    }

    allowed_value: {
      label: "Total 401 error responses"
      value: "total_401_error_responses"
    }

    allowed_value: {
      label: "Total 403 error responses"
      value: "total_403_error_responses"
    }

    allowed_value: {
      label: "Total 429 error responses"
      value: "total_429_error_responses"
    }

    allowed_value: {
      label: "Total client error responses"
      value: "total_client_error_responses"
    }

    allowed_value: {
      label: "Total data egress"
      value: "total_data_egress"
    }

    allowed_value: {
      label: "Total data ingress"
      value: "total_data_ingress"
    }

    allowed_value: {
      label: "Total delete requests"
      value: "total_delete_requests"
    }

    allowed_value: {
      label: "Total list requests"
      value: "total_list_requests"
    }

    allowed_value: {
      label: "Total read requests"
      value: "total_read_requests"
    }

    allowed_value: {
      label: "Total requests"
      value: "total_requests"
    }

    allowed_value: {
      label: "Total server error responses"
      value: "total_server_error_responses"
    }

    allowed_value: {
      label: "Total success responses"
      value: "total_success_responses"
    }

    allowed_value: {
      label: "Total update requests"
      value: "total_update_requests"
    }

    default_value: "total_requests"
    description: "This parameter allows users to specify the aggregated function for the 'Selected Measure' field. The default measure for this parameter is Total Objects."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Drill Helper Measures ----------------------
  # --------------------------------------------------------------------------------------------------------

  measure: drill_400_over_time {
    hidden: yes
    type: number
    sql: ${total_400_error_responses} ;;
    drill_fields: [snapshot_start_date, total_400_error_responses]
    description: "Drill helper for daily total_400_error_responses trend."
  }

  measure: drill_401_over_time {
    hidden: yes
    type: number
    sql: ${total_401_error_responses} ;;
    drill_fields: [snapshot_start_date, total_401_error_responses]
    description: "Drill helper for daily total_401_error_responses trend."
  }

  measure: drill_403_over_time {
    hidden: yes
    type: number
    sql: ${total_403_error_responses} ;;
    drill_fields: [snapshot_start_date, total_403_error_responses]
    description: "Drill helper for daily total_403_error_responses trend."
  }

  measure: drill_429_by_bucket {
    hidden: yes
    type: number
    sql: ${total_429_error_responses} ;;
    drill_fields: [bucket_name, total_429_error_responses]
    description: "Drill helper for Top-N 429 throttled buckets (1 dim + 1 measure)."
  }

  measure: drill_429_hot_prefixes {
    hidden: yes
    type: number
    sql: ${total_429_error_responses} ;;
    drill_fields: [bucket_name, bucket_activity__top_prefixes_429_errors.prefix, bucket_activity__top_prefixes_429_errors.total_errors]
    description: "Drill helper for Top-N throttled prefixes."
  }

  measure: drill_429_over_time {
    hidden: yes
    type: number
    sql: ${total_429_error_responses} ;;
    drill_fields: [snapshot_start_date, total_429_error_responses]
    description: "Drill helper for daily 429 error trend."
  }

  measure: drill_client_errors_over_time {
    hidden: yes
    type: number
    sql: ${total_client_error_responses} ;;
    drill_fields: [snapshot_start_date, total_client_error_responses]
    description: "Drill helper for daily total_client_error_responses trend."
  }

  measure: drill_deletes_over_time {
    hidden: yes
    type: number
    sql: ${total_delete_requests} ;;
    drill_fields: [snapshot_start_date, total_delete_requests]
    description: "Drill helper for daily total_delete_requests trend."
  }

  measure: drill_egress_by_bucket {
    hidden: yes
    type: number
    sql: ${total_data_egress} ;;
    drill_fields: [bucket_name, total_data_egress]
    description: "Drill helper for Top-N egress buckets (1 dim + 1 measure)."
  }

  measure: drill_egress_hot_prefixes {
    hidden: yes
    type: number
    sql: ${total_data_egress} ;;
    drill_fields: [bucket_name, bucket_activity__top_prefixes_response_bytes.prefix, bucket_activity__top_prefixes_response_bytes.total_egress_data]
    description: "Drill helper for Top-N egress prefixes."
  }

  measure: drill_egress_over_time {
    hidden: yes
    type: number
    sql: ${total_data_egress} ;;
    drill_fields: [snapshot_start_date, total_data_egress]
    description: "Drill helper for daily egress trend."
  }

  measure: drill_egress_vs_ingress_over_time {
    hidden: yes
    type: number
    sql: ${total_data_egress} ;;
    drill_fields: [snapshot_start_date, total_data_ingress, total_data_egress]
    description: "Drill helper for daily same-unit ingress vs egress comparison."
  }

  measure: drill_error_breakdown_over_time {
    hidden: yes
    type: number
    sql: ${total_errors} ;;
    drill_fields: [snapshot_start_date, total_429_error_responses, total_403_error_responses, total_server_error_responses]
    description: "Drill helper for daily error breakdown (429 vs 403 vs 5xx)."
  }

  measure: drill_error_rate_by_bucket {
    hidden: yes
    type: number
    sql: ${error_rate} ;;
    drill_fields: [bucket_name, error_rate]
    description: "Drill helper for Top-N buckets by error rate (1 dim + 1 measure)."
  }

  measure: drill_error_rate_over_time {
    hidden: yes
    type: number
    sql: ${error_rate} ;;
    drill_fields: [snapshot_start_date, error_rate]
    description: "Drill helper for daily error rate trend."
  }

  measure: drill_errors_by_bucket {
    hidden: yes
    type: number
    sql: ${total_errors} ;;
    drill_fields: [bucket_name, total_errors]
    description: "Drill helper for Top-N error buckets (1 dim + 1 measure)."
  }

  measure: drill_errors_over_time {
    hidden: yes
    type: number
    sql: ${total_errors} ;;
    drill_fields: [snapshot_start_date, total_errors]
    description: "Drill helper for daily total error trend."
  }

  measure: drill_ingress_by_bucket {
    hidden: yes
    type: number
    sql: ${total_data_ingress} ;;
    drill_fields: [bucket_name, total_data_ingress]
    description: "Drill helper for Top-N ingress buckets (1 dim + 1 measure)."
  }

  measure: drill_ingress_hot_prefixes {
    hidden: yes
    type: number
    sql: ${total_data_ingress} ;;
    drill_fields: [bucket_name, bucket_activity__top_prefixes_request_bytes.prefix, bucket_activity__top_prefixes_request_bytes.total_ingress_data]
    description: "Drill helper for Top-N ingress prefixes."
  }

  measure: drill_lists_over_time {
    hidden: yes
    type: number
    sql: ${total_list_requests} ;;
    drill_fields: [snapshot_start_date, total_list_requests]
    description: "Drill helper for daily total_list_requests trend."
  }

  measure: drill_pop_429_by_bucket {
    hidden: yes
    type: number
    sql: ${total_429_error_responses_current} ;;
    drill_fields: [bucket_name, total_429_error_responses_current, total_429_error_responses_previous]
    description: "PoP drill helper comparing current vs previous 429 Errors across top buckets."
  }

  measure: drill_pop_client_errors_by_bucket {
    hidden: yes
    type: number
    sql: ${total_client_error_responses_current} ;;
    drill_fields: [bucket_name, total_client_error_responses_current, total_client_error_responses_previous]
    description: "PoP drill helper comparing current vs previous Client Errors (4xx) across top buckets."
  }

  measure: drill_pop_egress_by_bucket {
    hidden: yes
    type: number
    sql: ${total_data_egress_current} ;;
    drill_fields: [bucket_name, total_data_egress_current, total_data_egress_previous]
    description: "PoP drill helper comparing current vs previous Data Egress across top buckets."
  }

  measure: drill_pop_error_rate_by_bucket {
    hidden: yes
    type: number
    sql: ${error_rate_current} ;;
    drill_fields: [bucket_name, error_rate_current, error_rate_previous]
    description: "PoP drill helper comparing current vs previous Error Rate across top buckets."
  }

  measure: drill_pop_ingress_by_bucket {
    hidden: yes
    type: number
    sql: ${total_data_ingress_current} ;;
    drill_fields: [bucket_name, total_data_ingress_current, total_data_ingress_previous]
    description: "PoP drill helper comparing current vs previous Data Ingress across top buckets."
  }

  measure: drill_pop_read_requests_by_bucket {
    hidden: yes
    type: number
    sql: ${total_read_requests_current} ;;
    drill_fields: [bucket_name, total_read_requests_current, total_read_requests_previous]
    description: "PoP drill helper comparing current vs previous Read Requests across top buckets."
  }

  measure: drill_pop_requests_by_bucket {
    hidden: yes
    type: number
    sql: ${total_requests_current} ;;
    drill_fields: [bucket_name, total_requests_current, total_requests_previous]
    description: "PoP drill helper comparing current vs previous Total Requests across top buckets."
  }

  measure: drill_pop_server_errors_by_bucket {
    hidden: yes
    type: number
    sql: ${total_server_error_responses_current} ;;
    drill_fields: [bucket_name, total_server_error_responses_current, total_server_error_responses_previous]
    description: "PoP drill helper comparing current vs previous Server Errors (5xx) across top buckets."
  }

  measure: drill_pop_success_responses_by_bucket {
    hidden: yes
    type: number
    sql: ${total_success_responses_current} ;;
    drill_fields: [bucket_name, total_success_responses_current, total_success_responses_previous]
    description: "PoP drill helper comparing current vs previous Success Responses (2xx) across top buckets."
  }

  measure: drill_reads_over_time {
    hidden: yes
    type: number
    sql: ${total_read_requests} ;;
    drill_fields: [snapshot_start_date, total_read_requests]
    description: "Drill helper for daily total_read_requests trend."
  }

  measure: drill_request_mix_over_time {
    hidden: yes
    type: number
    sql: ${total_requests} ;;
    drill_fields: [snapshot_start_date, total_read_requests, total_update_requests, total_delete_requests, total_list_requests]
    description: "Drill helper for daily request mix (Read/Update/Delete/List)."
  }

  measure: drill_requests_by_bucket {
    hidden: yes
    type: number
    sql: ${total_requests} ;;
    drill_fields: [bucket_name, total_requests]
    description: "Drill helper for Top-N request buckets (1 dim + 1 measure)."
  }

  measure: drill_requests_hot_prefixes {
    hidden: yes
    type: number
    sql: ${total_requests} ;;
    drill_fields: [bucket_name, bucket_activity__top_prefixes_highest_operations.prefix, bucket_activity__top_prefixes_highest_operations.total_operations]
    description: "Drill helper for Top-N highest-operation prefixes."
  }

  measure: drill_requests_over_time {
    hidden: yes
    type: number
    sql: ${total_requests} ;;
    drill_fields: [snapshot_start_date, total_requests]
    description: "Drill helper for daily total request trend."
  }

  measure: drill_selected_by_bucket {
    hidden: yes
    type: number
    sql: ${selected_measure} ;;
    drill_fields: [bucket_name, selected_measure]
    description: "Parameter-aware drill helper for Top-N buckets by selected metric."
  }

  measure: drill_selected_over_time {
    hidden: yes
    type: number
    sql: ${selected_measure} ;;
    drill_fields: [snapshot_start_date, selected_measure]
    description: "Parameter-aware drill helper for daily selected metric trend."
  }

  measure: drill_server_errors_over_time {
    hidden: yes
    type: number
    sql: ${total_server_error_responses} ;;
    drill_fields: [snapshot_start_date, total_server_error_responses]
    description: "Drill helper for daily total_server_error_responses trend."
  }

  measure: drill_success_over_time {
    hidden: yes
    type: number
    sql: ${total_success_responses} ;;
    drill_fields: [snapshot_start_date, total_success_responses]
    description: "Drill helper for daily total_success_responses trend."
  }

  measure: drill_updates_over_time {
    hidden: yes
    type: number
    sql: ${total_update_requests} ;;
    drill_fields: [snapshot_start_date, total_update_requests]
    description: "Drill helper for daily total_update_requests trend."
  }

  measure: drill_writes_over_time {
    hidden: yes
    type: number
    sql: ${total_write_requests} ;;
    drill_fields: [snapshot_start_date, total_write_requests]
    description: "Drill helper for daily total_write_requests trend."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Sets (Drill Fields) ------------------------
  # --------------------------------------------------------------------------------------------------------

  set: detail {
    fields: [
      bucket_name,
      location,
      snapshot_start_date,
      total_requests,
      total_errors,
      error_rate
    ]
  }

  set: error_drill {
    fields: [
      bucket_name,
      snapshot_start_date,
      total_client_error_responses,
      total_429_error_responses,
      total_403_error_responses,
      total_server_error_responses,
      error_rate
    ]
  }

  set: operations_drill {
    fields: [
      bucket_name,
      snapshot_start_date,
      total_requests,
      total_read_requests,
      total_write_requests,
      total_update_requests,
      total_delete_requests,
      total_list_requests
    ]
  }

  set: success_drill {
    fields: [
      bucket_name,
      snapshot_start_date,
      total_success_responses,
      total_requests,
      error_rate
    ]
  }

  set: throughput_drill {
    fields: [
      bucket_name,
      location,
      snapshot_start_date,
      total_data_ingress,
      total_data_egress
    ]
  }

  set: pop_error_rate_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      error_rate_current,
      error_rate_previous,
      error_rate_pop_change
    ]
  }

  set: pop_429_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      total_429_error_responses_current,
      total_429_error_responses_previous,
      total_429_error_responses_pop_change
    ]
  }

  set: pop_client_errors_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      total_client_error_responses_current,
      total_client_error_responses_previous,
      total_client_error_responses_pop_change
    ]
  }

  set: pop_egress_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      total_data_egress_current,
      total_data_egress_previous,
      total_data_egress_pop_change
    ]
  }

  set: pop_ingress_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      total_data_ingress_current,
      total_data_ingress_previous,
      total_data_ingress_pop_change
    ]
  }

  set: pop_read_requests_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      total_read_requests_current,
      total_read_requests_previous,
      total_read_requests_pop_change
    ]
  }

  set: pop_requests_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      total_requests_current,
      total_requests_previous,
      total_requests_pop_change
    ]
  }

  set: pop_server_errors_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      total_server_error_responses_current,
      total_server_error_responses_previous,
      total_server_error_responses_pop_change
    ]
  }

  set: pop_success_responses_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      total_success_responses_current,
      total_success_responses_previous,
      total_success_responses_pop_change
    ]
  }

  drill_fields: [detail*]
}
