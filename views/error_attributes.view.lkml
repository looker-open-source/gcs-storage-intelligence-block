# -------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: March 24, 2025
# Modified Date: Dec 16, 2026
# Purpose: Contains information about the Error Attributes View Table inside the Storage Intelligence linked Dataset.
# -------------------------------------------------------------------------
view: error_attributes {

  sql_table_name: `@{PROJECT_ID}.@{BIGQUERY_DATASET}.error_attributes_view` ;;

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
        COALESCE(CAST(${TABLE}.errorTime AS STRING), ''), '_',
        COALESCE(CAST(${TABLE}.errorCode AS STRING), ''), '_',
        COALESCE(${TABLE}.errorSource, ''), '_',
        COALESCE(${TABLE}.sourceGcsLocation, ''), '_',
        COALESCE(${TABLE}.bucketErrorRecord.bucketName, ''), '_',
        COALESCE(${TABLE}.bucketErrorRecord.serviceAccount, ''), '_',
        COALESCE(CAST(${TABLE}.projectErrorRecord.projectNumber AS STRING), ''), '_',
        COALESCE(${TABLE}.projectErrorRecord.organizationName, '')
      ) ;;
    description: "A hidden composite primary key built deterministically by concatenating the error timestamp, error code, error source, location, bucket error record, and project error record fields."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: bucket_error_record__bucket_name {
    label: "Bucket name"
    type: string
    sql: ${TABLE}.bucketErrorRecord.bucketName ;;
    group_label: "Bucket error record"
    group_item_label: "Bucket Name"
    link: {
      label: "Open Bucket in Google Cloud Console"
      url: "https://console.cloud.google.com/storage/browser/{{ value | encode_uri }}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    link: {
      label: "Explore Bucket Configuration & Security"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_attributes?fields=bucket_attributes.bucket_name,bucket_attributes.location,bucket_attributes.storage_class,bucket_attributes.public_access_prevention,bucket_attributes.uniform_bucket_level_access_status,bucket_attributes.bucket_default_encryption,bucket_attributes.total_storage_size&f[bucket_attributes.bucket_name]={{ value | url_encode }}&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The name of the Google Cloud Storage bucket identified in the error record. Use this dimension to pinpoint which specific bucket is triggering errors or failing to report data."
  }

  dimension: bucket_error_record__service_account {
    label: "Service account"
    type: string
    sql: ${TABLE}.bucketErrorRecord.serviceAccount ;;
    group_label: "Bucket error record"
    group_item_label: "Service Account"
    description: "The Google Cloud Service Account that encountered the error. Use this to identify which identity was attempting the operation."
  }

  dimension: error_code {
    label: "Error code"
    type: number
    sql: ${TABLE}.errorCode ;;
    html:
      {% if value == 2 or value == 6 %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FCE8E6;color:#C5221F;border:1px solid #EA4335;">{{ rendered_value }}</span>
      {% elsif value == 4 or value == 5 %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FEF7E0;color:#9A5B00;border:1px solid #F9AB00;">{{ rendered_value }}</span>
      {% elsif value == 1 or value == 3 %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#F3E8FD;color:#6A1B9A;border:1px solid #AB47BC;">{{ rendered_value }}</span>
      {% else %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:500;background-color:#F1F3F4;color:#5F6368;border:1px solid #DADCE0;">{{ rendered_value }}</span>
      {% endif %} ;;
    description: "The internal numeric identifier for the Storage Intelligence error, styled with WCAG-compliant severity pills (red for auth/permission errors 2 & 6, amber for config gaps 4 & 5, purple for org mismatch 1 & 3)."
  }

  dimension: error_source {
    label: "Error source"
    type: string
    sql: ${TABLE}.errorSource ;;
    drill_fields: [error_code, error_case, bucket_error_record__bucket_name]
    description: "The source that generated the GCS Storage Intelligence error."
  }

  dimension: project_error_record__organization_name {
    label: "Organization"
    type: string
    sql: ${TABLE}.projectErrorRecord.organizationName ;;
    group_label: "Project error record"
    group_item_label: "Organization name"
    description: "The name of the Google Cloud Organization that owns the project reporting the GCS Storage Intelligence error."
  }

  dimension: project_error_record__project_number {
    label: "Project number"
    type: string
    sql: CAST(NULLIF(${TABLE}.projectErrorRecord.projectNumber, 0) AS STRING) ;;
    group_label: "Project error record"
    group_item_label: "Project number"
    description: "The Google Cloud Project number associated with the GCS error."
  }

  dimension: source_gcs_location {
    label: "Location"
    type: string
    sql: ${TABLE}.sourceGcsLocation ;;
    description: "The Google Cloud region (e.g., 'us-central1') or multi-region (e.g., 'US') location associated with the GCS Storage Intelligence error."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Extra Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: error_case {
    label: "Error case"
    type: string
    sql:
      CASE
        WHEN ${error_code} = 1 THEN 'Source project does not belong to the organization'
        WHEN ${error_code} = 2 THEN 'Bucket authorization error'
        WHEN ${error_code} = 3 THEN 'Destination project does not belong to the organization'
        WHEN ${error_code} = 4 THEN 'Source project does not have Storage Intelligence configured'
        WHEN ${error_code} = 5 THEN 'Bucket does not have Storage Intelligence configured'
        WHEN ${error_code} = 6 THEN 'Bucket access authentication error'
      END;;
    description: "The human-readable explanation of the numeric 'Error Code'. Use this to identify the root cause of the failure, such as organization mismatches (Codes 1, 3), missing configurations (Codes 4, 5), or authorization errors (Codes 2, 6)."
  }

  dimension: error_message {
    label: "Error message"
    type: string
    sql:
    CASE
      WHEN ${error_code} = 1 THEN 'Source project ' || COALESCE(${project_error_record__project_number}, 'Project #') || ' does not belong to the organization ' || COALESCE(${project_error_record__organization_name}, 'Organization Name') || '.'
      WHEN ${error_code} = 2 THEN 'Permission denied for ingesting objects for bucket ' || COALESCE(${bucket_error_record__bucket_name}, 'Bucket Name') || '.'
      WHEN ${error_code} = 3 THEN 'Destination project ' || COALESCE(${project_error_record__project_number}, 'Project #') || ' not in organization ' || COALESCE(${project_error_record__organization_name}, 'Organization Name') || '.'
      WHEN ${error_code} = 4 THEN 'Source project ' || COALESCE(${project_error_record__project_number}, 'Project #') || ' does not have Storage Intelligence configured.'
      WHEN ${error_code} = 5 THEN 'Bucket ' || COALESCE(${bucket_error_record__bucket_name}, 'Bucket Name') || ' does not have Storage Intelligence configured.'
      WHEN ${error_code} = 6 THEN 'ACTIVITY_BUCKET_ACCESS_AUTHORIZATION_ERROR for bucket ' || COALESCE(${bucket_error_record__bucket_name}, 'Bucket Name') || '.'
    END ;;
    description: "The standard description for the error code. Provides a generic explanation of the failure (e.g., 'Bucket authorization error') without specific resource names, making it ideal for grouping and counting errors by type."
  }

  dimension: error_with_buckets {
    label: "Has associated bucket?"
    hidden: no
    type: yesno
    sql: ${bucket_error_record__bucket_name} IS NOT NULL  ;;
    description: "Returns 'Yes' if the error log identified a specific bucket name. Returns 'No' for project-wide configuration errors."
  }

  dimension: troubleshooting {
    label: "Troubleshooting"
    sql:
      CASE
        WHEN ${error_code} = 1 THEN 'Add source project ' || COALESCE(${project_error_record__project_number}, 'Project #') || ' to organization ' || COALESCE(${project_error_record__organization_name}, 'Organization Name') || '.'
        WHEN ${error_code} = 2 THEN 'Give service account ' || COALESCE(${bucket_error_record__service_account}, 'Service Account') || ' Identity and Access Management (IAM) permissions to allow ingestion of objects for ' || COALESCE(${bucket_error_record__bucket_name}, 'Bucket Name') || '.'
        WHEN ${error_code} = 3 THEN 'Add destination project ' || COALESCE(${project_error_record__project_number}, 'Project #') || ' to ' || COALESCE(${project_error_record__organization_name}, 'Organization Name') || '.'
        WHEN ${error_code} = 4 THEN 'Configure Storage Intelligence for the source project ' || COALESCE(${project_error_record__project_number}, 'Project #') || '.'
        WHEN ${error_code} = 5 THEN 'Configure Storage Intelligence for the bucket ' || COALESCE(${bucket_error_record__bucket_name}, 'Bucket Name') || '.'
        WHEN ${error_code} = 6 THEN 'Grant service account ' || COALESCE(${bucket_error_record__service_account}, 'Service Account') || ' Identity and Access Management (IAM) permissions to allow ingestion of activity for bucket ' || COALESCE(${bucket_error_record__bucket_name}, 'Bucket Name') || '.'
      END;;
    description: "The recommended resolution step for the specific error. Follow these instructions (e.g., 'Grant IAM permissions') to resolve configuration or authorization issues."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimension Group -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension_group: error {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.errorTime ;;
    description: "The date and time when the Storage Intelligence error was logged. Use this to identify when failures started occurring or to analyze error trends over time."
  }

  ################################## Measures ##################################

  measure: total_errors {
    value_format_name: decimal_0
    label: "Total errors"
    type: count
    link: {
      label: "Errors by Case (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"error_attributes.total_errors\":\"#D93025\"},\"defaults_version\":1}' %}{{ drill_errors_by_case._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=error_attributes.total_errors+desc&limit=25"
    }
    link: {
      label: "Latest 100 Error Records"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_latest_errors._link | replace: '&limit=500', '' }}&sorts=error_attributes.error_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The total number of Storage Intelligence failures logged during the selected timeframe."
    drill_fields: [detail*]
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Drill Helper Measures ----------------------
  # --------------------------------------------------------------------------------------------------------

  measure: drill_errors_by_case {
    hidden: yes
    type: number
    sql: ${total_errors} ;;
    drill_fields: [error_case, total_errors]
    description: "Drill helper for errors grouped by error case (1 dim + 1 measure)."
  }

  measure: drill_latest_errors {
    hidden: yes
    type: number
    sql: ${total_errors} ;;
    drill_fields: [detail*]
    description: "Drill helper for latest 100 Storage Intelligence collection errors."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Sets (Drill Fields) ------------------------
  # --------------------------------------------------------------------------------------------------------

  set: detail {
    fields: [
      error_time,
      error_code,
      error_case,
      bucket_error_record__bucket_name,
      project_error_record__project_number,
      troubleshooting
    ]
  }

  drill_fields: [detail*]
}
