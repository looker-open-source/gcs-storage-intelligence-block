# -------------------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Feb 12, 2026
# Modified Date: Dec 2, 2026
# Purpose: Contains information about the Bucket Activity View Table inside the Storage Intelligence linked Dataset. This view specifically is related to the top object prefixes that experienced the highest volume of 429 (Too Many Requests) errors during the hourly capture period.
# -------------------------------------------------------------------------------------

view: bucket_activity__top_prefixes_429_errors {

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Primary Key -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: primary_key {
    label: "Primary key"
    hidden: yes
    primary_key: yes
    type: string
    sql: CONCAT(COALESCE(${bucket_activity.primary_key}, ''), '_', COALESCE(${TABLE}.prefix, '')) ;;
    description: "A composite primary key uniquely identifying each top prefix 429 error record per bucket activity window."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------


  dimension: errors_count {
    label: "Hourly-based errors"
    type: number
    sql: ${TABLE}.count ;;
    hidden: yes
    description: "The total count of 'Too Many Requests' (429) errors attributed to this specific object prefix during the hourly capture period. This metric quantifies the intensity of the rate-limiting event for the identified hotspot."
  }

  dimension: prefix {
    label: "Top object prefix"
    type: string
    sql: ${TABLE}.prefix ;;
    link: {
      label: "Open Prefix in Google Cloud Console"
      url: "{% assign _proj_q = '' %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}{% assign _proj_q = project_attributes.project_id._value | url_encode | prepend: '?project=' %}{% endif %}{% endif %}{% if bucket_activity.bucket_name._is_selected %}{% if bucket_activity.bucket_name._value != blank and value != '-' and value != blank %}https://console.cloud.google.com/storage/browser/{{ bucket_activity.bucket_name._value | encode_uri }}/{{ value | encode_uri | replace: '%2F', '/' }}{{ _proj_q }}{% endif %}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    link: {
      label: "Inspect 429 Prefix Requests in Object Events Explore"
      url: "{% if bucket_activity.bucket_name._is_selected %}{% if bucket_activity.bucket_name._value != blank and value != '-' and value != blank %}{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.response_status,object_events.error_reason,object_events.request_processing_time&f[object_events.bucket_name]={{ bucket_activity.bucket_name._value | url_encode }}&f[object_events.object_name]={{ value | url_encode }}%25&f[object_events.response_status]=429&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis{% endif %}{% endif %}"
    }
    description: "The object key prefix (folder path) associated with the error count. Represents the directory structure where rate-limiting occurred."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: total_errors {
    value_format_name: decimal_0
    group_label: "Request status"
    label: "Total 429 errors"
    type: sum
    sql: ${errors_count} ;;
    description: "The total count of 'Too Many Requests' (429) errors aggregated for the identified object prefixes."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Sets (Drill Fields) ------------------------
  # --------------------------------------------------------------------------------------------------------

  set: detail {
    fields: [
      bucket_activity.bucket_name,
      prefix,
      total_errors
    ]
  }

  drill_fields: [detail*]
}
