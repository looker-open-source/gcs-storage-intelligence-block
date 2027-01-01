# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: March 24, 2025
# Modified Date: Dec 3, 2026
# Purpose: Contains information about the Events View inside the Storage Intelligence linked Dataset.
# --------------------------------------------------------------------------

view: events {

  sql_table_name: `@{PROJECT_ID}.@{BIGQUERY_DATASET}.events_view` ;;

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Primary Key -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: primary_key {
    label: "Primary key"
    hidden: yes
    primary_key: yes
    type: string
    sql:
      TO_HEX(
        SHA256(
          CONCAT(
            COALESCE(CAST(${TABLE}.eventCode AS STRING), ''),
            COALESCE(CAST(${TABLE}.eventTime AS STRING), ''),
            COALESCE(${TABLE}.manifest.viewName, 'activity'),
            COALESCE(
              ${TABLE}.manifest.location,
              ${TABLE}.activityJournal.location,
              'global'
            ),
            COALESCE(
            CAST(${TABLE}.manifest.snapshotTime AS STRING),
            CAST(${TABLE}.activityJournal.windowStartTime AS STRING),
            'no-snapshot'
            )
          )
        )
      ) ;;
    description: "A deterministic MD5 hash used as a primary key, combining event code, time, location, and source view."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: activity_location {
    type: string
    sql: ${TABLE}.activityJournal.location ;;
    group_label: "Activity journal"
    group_item_label: "Location"
    description: "The region or multi-region location of the source Google Cloud Storage (GCS). This field only applies for Activity tables."
  }

  dimension: event_code {
    label: "Event code"
    type: number
    sql: ${TABLE}.eventCode ;;
    description: "A unique code identifying each distinct event type. 1: Regional bucket/object attributes; 2: All-region attribute tables; 3: Regional activity tables."
  }

  dimension: location {
    type: string
    sql: ${TABLE}.manifest.location ;;
    group_label: "Manifest"
    group_item_label: "Location"
    description: "The region or multi-region location of the source Google Cloud Storage (GCS) bucket or object. This field only applies for Metadata tables."
  }

  dimension: view_name {
    type: string
    sql: ${TABLE}.manifest.viewName ;;
    group_label: "Manifest"
    group_item_label: "View name"
    drill_fields: [general_location, code_label]
    description: "The type of table from which this data was derived. This field only applies for Metadata tables."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimension Group -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension_group: activity_journal_window_end {
    label: "Activity journal window end"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.activityJournal.windowEndTime ;;
    description: "The windowEndTime field in the GCS Storage Intelligence table is a timestamp string in RFC 3339 format. It represents the point-in-time when the regional activity data finalized capturing requests on a project, bucket or object level. This is an hourly-based log."
  }

  dimension_group: activity_journal_window_start {
    label: "Activity journal window start"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.activityJournal.windowStartTime ;;
    description: "The windowStartTime field in the GCS Storage Intelligence table is a timestamp string in RFC 3339 format. It represents the point-in-time when the regional activity data started capturing requests on a project, bucket or object level. This is an hourly-based log."
  }

  dimension_group: event {
    group_label: "Event time"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year, hour_of_day]
    sql: ${TABLE}.eventTime ;;
    description: "The eventTime field in the GCS Storage Intelligence table is a timestamp in RFC 3339 format. It represents the point-in-time when the event was completed. This field applies for both: metadata and Activity tables."
  }

  dimension_group: global_manifest_snapshot {
    label: "Global manifest snapshot"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.globalManifest.snapshotTime ;;
    description: "The global manifest snapshotTime field in the GCS Storage Intelligence table is a timestamp string in RFC 3339 format. It represents the specific date used to group the daily snapshots of the Bucket or Object metadata tables. This field is only available when the eventCode is 2, which indicates that all metadata tables were ingested for each available region."
  }

  dimension_group: manifest_snapshot {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.manifest.snapshotTime ;;
    description: "The regional manifest snapshotTime field in the GCS Storage Intelligence table is a timestamp string in RFC 3339 format. It represents the snapshot timestamp for a single-region metadata view refresh (eventCode 1)."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Extra Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: code_label {
    type: string
    group_label: "General"
    group_item_label: "Code label"
    sql:
      CASE
        WHEN ${TABLE}.eventCode = 1 THEN 'Metadata Single Region - Event'
        WHEN ${TABLE}.eventCode = 2 THEN 'Metadata Full Regions - Ingestion Completion'
        WHEN ${TABLE}.eventCode = 3 THEN 'Activity Single Region - Event'
      END;;
    description: "A descriptive label for the GCS Storage Intelligence eventCode. Use this auxiliary field to understand the meaning of the numeric event codes."
  }

  dimension: general_location {
    type: string
    group_label: "General"
    group_item_label: "Location"
    sql:
      CASE
        WHEN ${TABLE}.eventCode = 2 THEN 'Global'
        WHEN ${TABLE}.manifest.location IS NOT NULL THEN ${TABLE}.manifest.location
        WHEN ${TABLE}.activityJournal.location IS NOT NULL THEN ${TABLE}.activityJournal.location
      END;;
    description: "Combines manifest.location, activityJournal.location, and 'Global' (eventCode 2) into a single auxiliary field for grouping across all event types."
  }

  dimension: general_view_name {
    type: string
    group_label: "General"
    group_item_label: "View name"
    sql:
      CASE
        WHEN ${TABLE}.eventCode = 2 THEN 'All Metadata Views (Global)'
        WHEN ${TABLE}.manifest.location IS NOT NULL THEN ${TABLE}.manifest.viewName
        WHEN ${TABLE}.activityJournal.location IS NOT NULL THEN 'Activity Views'
      END;;
    description: "Categorizes the data source. Displays the specific Metadata view name for single-region metadata records, 'All Metadata Views (Global)' for full-region completions (eventCode 2), or 'Activity Views' for regional activity logs."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Extra Dimension Group -------------------------------
  # --------------------------------------------------------------------------------------------------------


  dimension_group: general_display {
    group_label: "General display time"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql:
      CASE
        WHEN ${TABLE}.manifest.snapshotTime IS NOT NULL THEN ${TABLE}.manifest.snapshotTime
        WHEN ${TABLE}.activityJournal.windowStartTime IS NOT NULL THEN ${TABLE}.activityJournal.windowStartTime
        WHEN ${TABLE}.globalManifest.snapshotTime IS NOT NULL THEN ${TABLE}.globalManifest.snapshotTime
      END;;
    description: "An auxiliary field to group manifest.snapshotTime, activityJournal.windowStartTime, and globalManifest.snapshotTime into a unified display timestamp."
  }

  dimension: general_display_time_date_hour {
    group_label: "General display time"
    label: "Date and hour"
    type: date_time
    sql: TIMESTAMP_TRUNC(${general_display_raw}, HOUR) ;;
    html: {{ value | date: "%Y-%m-%d %H:00" }} ;;
    description: "An auxiliary field to group manifest.snapshotTime, activityJournal.windowStartTime, and globalManifest.snapshotTime truncated to the hour."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: total_events {
    value_format_name: decimal_0
    label: "Total events"
    type: count
    link: {
      label: "Pipeline Events by Status Code (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"events.total_events\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_events_by_code._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=events.total_events+desc&limit=25"
    }
    description: "A measure that counts the total number of events."
  }

  measure: total_global_metadata_events {
    value_format_name: decimal_0
    label: "Total global metadata events"
    type: count
    filters: [event_code: "2"]
    drill_fields: [event_time, global_manifest_snapshot_time, code_label, general_view_name, general_location]
    description: "The total count of global metadata ingestion completion events (eventCode 2), emitted when bucket and object metadata views across all source locations finish loading for a snapshot."
  }

  measure: total_single_region_activity_events {
    value_format_name: decimal_0
    label: "Total single region activity events"
    type: count
    filters: [event_code: "3"]
    description: "The total count of activity events specific to a single region."
  }

  measure: total_single_region_events {
    value_format_name: decimal_0
    label: "Total single region events"
    type: count
    filters: [event_code: "1, 3"]
    description: "The total count of events specific to a single region. This measure excludes global full-region ingestion events."
  }

  measure: total_single_region_metadata_events {
    value_format_name: decimal_0
    label: "Total single region metadata events"
    type: count
    filters: [event_code: "1"]
    description: "The total count of metadata events specific to a single region."
  }

  measure: total_snapshots {
    value_format_name: decimal_0
    label: "Total snapshots"
    type: count_distinct
    sql: ${manifest_snapshot_time} ;;
    drill_fields: [manifest_snapshot_time, general_view_name, general_location, code_label]
    description: "A measure that counts all the distinct snapshots."
  }



  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Drill Helper Measures ----------------------
  # --------------------------------------------------------------------------------------------------------

  measure: drill_events_by_code {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [code_label, total_events]
    description: "Drill helper for Storage Intelligence dataset pipeline events by status code label."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Sets (Drill Fields) ------------------------
  # --------------------------------------------------------------------------------------------------------

  set: detail {
    fields: [
      event_time,
      code_label,
      general_view_name,
      general_location,
      general_display_time
    ]
  }

  drill_fields: [detail*]
}
