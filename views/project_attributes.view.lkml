# -------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: March 24, 2025
# Modified Date: Dec 9, 2026
# Purpose: Contains information about the Project Attributes View Table inside the Storage Intelligence linked Dataset.
# -------------------------------------------------------------------------

view: project_attributes {
  derived_table: {
    sql:
      SELECT
        name,
        id,
        CAST(number AS STRING) AS number
      FROM
        `@{PROJECT_ID}.@{BIGQUERY_DATASET}.project_attributes_view`
      WHERE
        number IS NOT NULL
      QUALIFY
        ROW_NUMBER() OVER (
          PARTITION BY number
          ORDER BY snapshotTime DESC, id DESC, name DESC
        ) = 1 ;;
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Primary Key -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: project {
    label: "Project number"
    primary_key: yes
    type: string
    sql: CAST(${TABLE}.number AS STRING) ;;
    description: "The Google Cloud project number associated with the project ID"
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: project_id {
    label: "Project ID"
    type: string
    sql: ${TABLE}.id ;;
    link: {
      label: "Explore Project Buckets & Storage"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_attributes?fields=bucket_attributes.bucket_name,bucket_attributes.location,bucket_attributes.storage_class,bucket_attributes.total_storage_size,bucket_attributes.object_sum&f[project_attributes.project_id]={{ value | url_encode }}&sorts=bucket_attributes.total_storage_size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Explore Project Objects & Storage Classes"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_attributes.total_storage_size\":\"#1A73E8\",\"object_attributes.object_count\":\"#7CB342\"},\"y_axes\":[{\"label\":\"Total Storage Size\",\"orientation\":\"left\",\"series\":[{\"id\":\"object_attributes.total_storage_size\",\"name\":\"Total storage size\",\"axisId\":\"object_attributes.total_storage_size\"}],\"showLabels\":true,\"showValues\":true},{\"label\":\"Total Objects\",\"orientation\":\"right\",\"series\":[{\"id\":\"object_attributes.object_count\",\"name\":\"Total objects\",\"axisId\":\"object_attributes.object_count\"}],\"showLabels\":true,\"showValues\":true}],\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_attributes?fields=object_attributes.storage_class,object_attributes.object_count,object_attributes.total_storage_size&f[project_attributes.project_id]={{ value | url_encode }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_attributes.total_storage_size+desc&limit=25"
    }
    link: {
      label: "Explore Project Activity & Error Trends"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/project_activity?fields=project_activity.snapshot_start_date,project_attributes.project_id,project_activity.total_requests,project_activity.total_429_error_responses,project_activity.error_rate,project_activity.total_data_egress&f[project_attributes.project_id]={{ value | url_encode }}&sorts=project_activity.snapshot_start_date+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Explore Project Bucket Activity & 429s"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_activity?fields=bucket_activity.bucket_name,bucket_activity.location,bucket_activity.total_requests,bucket_activity.total_429_error_responses,bucket_activity.error_rate,bucket_activity.total_data_egress&f[project_attributes.project_id]={{ value | url_encode }}&sorts=bucket_activity.total_requests+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Explore Project Cross-Region Egress (Bucket-Grouped)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"series_labels\":{\"bucket_region_activity.selected_measure\":\"Total Requested Region\",\"bucket_totals_summary.selected_measure\":\"Total Bucket Origin\"},\"series_cell_visualizations\":{\"bucket_region_activity.selected_measure\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E8F0FE\",\"#1A73E8\"]}},\"bucket_region_activity.traffic_percentage\":{\"is_active\":true,\"palette\":{\"palette_id\":\"custom\",\"collection_id\":\"custom\",\"custom_colors\":[\"#E0F7FA\",\"#2BB8CA\"]}},\"bucket_totals_summary.selected_measure\":{\"is_active\":false}},\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_region_activity?fields=bucket_region_activity.bucket_name,project_attributes.project_id,bucket_region_activity.bucket_location,bucket_region_activity.request_location,bucket_region_activity.selected_measure,bucket_region_activity.traffic_percentage,bucket_totals_summary.selected_measure&f[project_attributes.project_id]={{ value | url_encode }}&f[bucket_region_activity.aggregate_function]=total%5E_data%5E_egress&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=bucket_totals_summary.selected_measure+desc,bucket_region_activity.bucket_name+asc,bucket_region_activity.traffic_percentage+desc&limit=100"
    }
    description: "The Project ID is a unique, immutable identifier for your GCP project. It is a globally unique string, often derived from the project name."
  }

  dimension: project_name {
    label: "Project name"
    type: string
    sql: ${TABLE}.name ;;
    link: {
      label: "Explore Project Activity & Error Trends"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/project_activity?fields=project_activity.snapshot_start_date,project_attributes.project_id,project_activity.total_requests,project_activity.total_429_error_responses,project_activity.error_rate,project_activity.total_data_egress&f[project_attributes.project_name]={{ value | url_encode }}&sorts=project_activity.snapshot_start_date+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Explore Project Buckets & Storage"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_attributes?fields=bucket_attributes.bucket_name,bucket_attributes.location,bucket_attributes.storage_class,bucket_attributes.total_storage_size,bucket_attributes.object_sum&f[project_attributes.project_name]={{ value | url_encode }}&sorts=bucket_attributes.total_storage_size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The name of the Google Cloud Storage (GCS) project from which data is being sourced."
  }

}
