# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Dec 16, 2026
# Modified Date: Dec 17, 2026
# Purpose: Zero-cost cross-dashboard navigation bar, Previous/Next buttons, and Dataset Status banner preserving applicable filters across all 9 GCS Storage Intelligence dashboards.
# --------------------------------------------------------------------------

view: dashboard_navigation {
  derived_table: {
    sql:
      SELECT
        1 AS nav_id,
        {% assign _pn_sql = _filters['dashboard_navigation.project_name_filter'] | strip %}
        {% assign _pi_sql = _filters['dashboard_navigation.project_id_filter'] | strip %}
        {% if dashboard_navigation.project_name_filter._is_filtered and _pn_sql != "" %}
          COALESCE((
            SELECT
              CASE
                WHEN COUNT(DISTINCT id) BETWEEN 1 AND 10
                THEN STRING_AGG(DISTINCT id, ',' ORDER BY id)
                ELSE ''
              END
            FROM `@{PROJECT_ID}.@{BIGQUERY_DATASET}.project_attributes_view`
            WHERE {% condition dashboard_navigation.project_name_filter %} name {% endcondition %}
              AND id IS NOT NULL
          ), '')
        {% else %}
          ''
        {% endif %} AS resolved_project_ids,
        {% if dashboard_navigation.project_id_filter._is_filtered and _pi_sql != "" %}
          COALESCE((
            SELECT
              CASE
                WHEN COUNT(DISTINCT name) BETWEEN 1 AND 10
                THEN STRING_AGG(DISTINCT REPLACE(name, ',', '^,'), ',' ORDER BY REPLACE(name, ',', '^,'))
                ELSE ''
              END
            FROM `@{PROJECT_ID}.@{BIGQUERY_DATASET}.project_attributes_view`
            WHERE {% condition dashboard_navigation.project_id_filter %} id {% endcondition %}
              AND name IS NOT NULL
          ), '')
        {% else %}
          ''
        {% endif %} AS resolved_project_names ;;
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Primary Key -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: nav_id {
    description: "Synthetic single-row primary key for the zero-cost dashboard navigation view."
    hidden: yes
    primary_key: yes
    type: number
    sql: ${TABLE}.nav_id ;;
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Parameters -------------------------------
  # --------------------------------------------------------------------------------------------------------

  parameter: active_dashboard {
    description: "Explicitly identifies the currently active dashboard so the active navigation pill never goes stale under Looker cache."
    type: unquoted
    default_value: "general"

    allowed_value: {
      label: "General Analysis"
      value: "general"
    }
    allowed_value: {
      label: "Cost Management"
      value: "cost"
    }
    allowed_value: {
      label: "Security & Compliance"
      value: "security"
    }
    allowed_value: {
      label: "Context Catalog"
      value: "context"
    }
    allowed_value: {
      label: "Bucket Activity"
      value: "bucketactivity"
    }
    allowed_value: {
      label: "Project Activity"
      value: "projectactivity"
    }
    allowed_value: {
      label: "Object Events"
      value: "objectevents"
    }
    allowed_value: {
      label: "Bucket Region Activity"
      value: "bucketregionactivity"
    }
    allowed_value: {
      label: "Dataset Status"
      value: "datasetstatus"
    }
  }

  parameter: size_unit_param {
    description: "Captures the active storage/object size unit across storage-scale dashboards (General Analysis, Cost Management, Security & Compliance, Object Events)."
    type: unquoted
    default_value: "GiB"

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
  }

  parameter: throughput_size_unit_param {
    description: "Captures the active throughput size unit across activity dashboards (Bucket Activity, Project Activity, Bucket Region Activity)."
    type: unquoted
    default_value: "TiB"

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
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Filter-only Fields -------------------------------
  # --------------------------------------------------------------------------------------------------------

  filter: bucket_name_filter {
    description: "Captures the active Bucket name dashboard filter for cross-dashboard transfer."
    type: string
  }

  filter: date_range_filter {
    description: "Captures the active activity date or timestamp window for cross-dashboard transfer."
    type: date
  }

  filter: location_filter {
    description: "Captures the active GCS bucket location, source location, or event location filter for cross-dashboard transfer."
    type: string
  }

  filter: project_id_filter {
    description: "Captures the active Project ID filter (Context Catalog) and translates it to Project name for other dashboards."
    type: string
  }

  filter: project_name_filter {
    description: "Captures the active Project name filter and translates it to Project ID for Context Catalog."
    type: string
  }

  filter: storage_class_filter {
    description: "Captures the active GCS Storage Class filter for transfer between Cost Management and Object Events."
    type: string
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: dataset_status_banner {
    label: "Dataset Status Navigation Banner"
    description: "Renders the General Analysis bottom call-to-action card linking to the Dataset Status dashboard while preserving the active GCS Location filter (Event location and Error location)."
    type: string
    sql: 'dataset_status' ;;
    html:
      {%- if dashboard_navigation.location_filter._is_filtered -%}
        {%- assign _loc = _filters['dashboard_navigation.location_filter'] | default: "" | strip -%}
      {%- else -%}
        {%- assign _loc = "" -%}
      {%- endif -%}
      {%- if _loc != "" and _loc != "Global" -%}
        {%- assign _e_loc = _loc | url_encode -%}
        {%- assign _qs_ds = "?Event+location=" | append: _e_loc | append: "&Error+location=" | append: _e_loc -%}
      {%- else -%}
        {%- assign _qs_ds = "" -%}
      {%- endif -%}
      <div style="width: 100%; box-sizing: border-box; white-space: normal; line-height: 1.4; font-family: 'Google Sans', Roboto, Arial, sans-serif; border: 3px solid #70757a; border-radius: 12px; padding: 24px 36px; background-color: #ffffff;">
        <table style="width: 100%; border-collapse: collapse; border: 0;">
          <tr>
            <td style="width: 48%; vertical-align: middle; padding: 0 24px 0 0; border: 0;">
              <div style="background-color: #dbdbdb; padding: 18px 20px; border-radius: 8px; color: #000000; font-size: 16px; line-height: 1.5; text-align: left;">Track the Storage Intelligence errors and ingestion process:</div>
            </td>
            <td style="width: 52%; vertical-align: middle; padding: 0; border: 0;">
              <a href="/dashboards/{{ _model._name }}::dataset_status{{ _qs_ds }}" style="background-color: #4db652; color: #ffffff; text-decoration: none; padding: 18px 20px; border-radius: 50px; font-size: 20px; font-weight: 700; line-height: 1.25; box-shadow: 0px 4px 6px rgba(0,0,0,0.15); display: block; text-align: center; width: 100%; box-sizing: border-box;">Storage Intelligence - Dataset status</a>
            </td>
          </tr>
        </table>
      </div>
    ;;
  }

  dimension: navigation_bar {
    label: "Dashboard Navigation Bar"
    description: "Renders the 2-row Google Material cross-dashboard navigation bar while preserving all applicable active dashboard filters."
    type: string
    sql: CONCAT('P:', ${TABLE}.resolved_project_ids, '||N:', ${TABLE}.resolved_project_names) ;;
    html:
      {%- assign _active = active_dashboard._parameter_value | default: "" | strip -%}
      {%- assign _parts = value | default: "P:||N:" | split: "||" -%}
      {%- assign _resolved_pids = _parts[0] | default: "" | remove_first: "P:" | strip -%}
      {%- assign _resolved_pnames = _parts[1] | default: "" | remove_first: "N:" | strip -%}

      {%- if dashboard_navigation.project_name_filter._is_filtered -%}
        {%- assign _pn_raw = _filters['dashboard_navigation.project_name_filter'] | default: "" | strip -%}
      {%- else -%}
        {%- assign _pn_raw = "" -%}
      {%- endif -%}
      {%- if dashboard_navigation.project_id_filter._is_filtered -%}
        {%- assign _pi_raw = _filters['dashboard_navigation.project_id_filter'] | default: "" | strip -%}
      {%- else -%}
        {%- assign _pi_raw = "" -%}
      {%- endif -%}

      {%- if _pn_raw != "" -%}
        {%- assign _proj_name = _pn_raw -%}
      {%- elsif _resolved_pnames != "" -%}
        {%- assign _proj_name = _resolved_pnames -%}
      {%- else -%}
        {%- assign _proj_name = "" -%}
      {%- endif -%}
      {%- if _pi_raw != "" -%}
        {%- assign _proj_id = _pi_raw -%}
      {%- elsif _resolved_pids != "" -%}
        {%- assign _proj_id = _resolved_pids -%}
      {%- else -%}
        {%- assign _proj_id = "" -%}
      {%- endif -%}

      {%- if dashboard_navigation.bucket_name_filter._is_filtered -%}
        {%- assign _bucket = _filters['dashboard_navigation.bucket_name_filter'] | default: "" | strip -%}
      {%- else -%}
        {%- assign _bucket = "" -%}
      {%- endif -%}
      {%- if dashboard_navigation.location_filter._is_filtered -%}
        {%- assign _loc_raw = _filters['dashboard_navigation.location_filter'] | default: "" | strip -%}
        {%- if _loc_raw == "Global" -%}
          {%- assign _loc = "" -%}
        {%- else -%}
          {%- assign _loc = _loc_raw -%}
        {%- endif -%}
      {%- else -%}
        {%- assign _loc = "" -%}
      {%- endif -%}
      {%- if dashboard_navigation.date_range_filter._is_filtered -%}
        {%- assign _date = _filters['dashboard_navigation.date_range_filter'] | default: "" | strip -%}
      {%- else -%}
        {%- assign _date = "" -%}
      {%- endif -%}
      {%- if dashboard_navigation.storage_class_filter._is_filtered -%}
        {%- assign _sclass = _filters['dashboard_navigation.storage_class_filter'] | default: "" | strip -%}
      {%- else -%}
        {%- assign _sclass = "" -%}
      {%- endif -%}

      {%- assign _su_raw = size_unit_param._parameter_value | default: "" | strip -%}
      {%- if size_unit_param._is_filtered and _su_raw != "" and _su_raw != "GiB" and _su_raw != "NULL" -%}
        {%- assign _su = _su_raw -%}
      {%- else -%}
        {%- assign _su = "" -%}
      {%- endif -%}

      {%- assign _tu_raw = throughput_size_unit_param._parameter_value | default: "" | strip -%}
      {%- if _active == "bucketregionactivity" -%}
        {%- assign _tu_src_default = "PiB" -%}
      {%- else -%}
        {%- assign _tu_src_default = "TiB" -%}
      {%- endif -%}
      {%- if throughput_size_unit_param._is_filtered and _tu_raw != "" and _tu_raw != _tu_src_default and _tu_raw != "NULL" -%}
        {%- assign _tu = _tu_raw -%}
      {%- else -%}
        {%- assign _tu = "" -%}
      {%- endif -%}

      {%- assign _e_proj_name = _proj_name | url_encode -%}
      {%- assign _e_proj_id = _proj_id | url_encode -%}
      {%- assign _e_bucket = _bucket | url_encode -%}
      {%- assign _e_loc = _loc | url_encode -%}
      {%- assign _e_date = _date | url_encode -%}
      {%- assign _e_sclass = _sclass | url_encode -%}
      {%- assign _e_su = _su | url_encode -%}
      {%- assign _e_tu = _tu | url_encode -%}

      {%- assign _qs_ga = "" -%}
      {%- if _proj_name != "" -%}{%- assign _qs_ga = _qs_ga | append: "?1+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
      {%- if _bucket != "" -%}{%- if _qs_ga == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_ga = _qs_ga | append: _sep | append: "2+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
      {%- if _loc != "" -%}{%- if _qs_ga == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_ga = _qs_ga | append: _sep | append: "3+-+Location=" | append: _e_loc -%}{%- endif -%}
      {%- if _su != "" -%}{%- if _qs_ga == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_ga = _qs_ga | append: _sep | append: "4+-+Storage+size+unit=" | append: _e_su -%}{%- endif -%}

      {%- assign _qs_cm = "" -%}
      {%- if _proj_name != "" -%}{%- assign _qs_cm = _qs_cm | append: "?1+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
      {%- if _bucket != "" -%}{%- if _qs_cm == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_cm = _qs_cm | append: _sep | append: "2+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
      {%- if _loc != "" -%}{%- if _qs_cm == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_cm = _qs_cm | append: _sep | append: "3+-+Location=" | append: _e_loc -%}{%- endif -%}
      {%- if _su != "" -%}{%- if _qs_cm == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_cm = _qs_cm | append: _sep | append: "4+-+Size+unit=" | append: _e_su -%}{%- endif -%}
      {%- if _sclass != "" -%}{%- if _qs_cm == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_cm = _qs_cm | append: _sep | append: "5+-+Storage+class=" | append: _e_sclass -%}{%- endif -%}
      {%- if _date != "" -%}{%- if _qs_cm == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_cm = _qs_cm | append: _sep | append: "Request+completion+time=" | append: _e_date -%}{%- endif -%}

      {%- assign _qs_sc = "" -%}
      {%- if _proj_name != "" -%}{%- assign _qs_sc = _qs_sc | append: "?1+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
      {%- if _bucket != "" -%}{%- if _qs_sc == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_sc = _qs_sc | append: _sep | append: "2+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
      {%- if _su != "" -%}{%- if _qs_sc == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_sc = _qs_sc | append: _sep | append: "3+-+Storage+size+unit=" | append: _e_su -%}{%- endif -%}

      {%- assign _qs_cc = "" -%}
      {%- if _proj_id != "" -%}{%- assign _qs_cc = _qs_cc | append: "?1+-+Project+ID=" | append: _e_proj_id -%}{%- endif -%}
      {%- if _bucket != "" -%}{%- if _qs_cc == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_cc = _qs_cc | append: _sep | append: "2+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
      {%- if _loc != "" -%}{%- if _qs_cc == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_cc = _qs_cc | append: _sep | append: "3+-+Location=" | append: _e_loc -%}{%- endif -%}

      {%- assign _qs_ba = "" -%}
      {%- if _date != "" -%}{%- assign _qs_ba = _qs_ba | append: "?1+-+Snapshot+start+date=" | append: _e_date -%}{%- endif -%}
      {%- if _proj_name != "" -%}{%- if _qs_ba == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_ba = _qs_ba | append: _sep | append: "2+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
      {%- if _bucket != "" -%}{%- if _qs_ba == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_ba = _qs_ba | append: _sep | append: "3+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
      {%- if _loc != "" -%}{%- if _qs_ba == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_ba = _qs_ba | append: _sep | append: "4+-+Location=" | append: _e_loc -%}{%- endif -%}
      {%- if _tu != "" -%}{%- if _qs_ba == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_ba = _qs_ba | append: _sep | append: "5+-+Throughput+size+unit=" | append: _e_tu -%}{%- endif -%}

      {%- assign _qs_pa = "" -%}
      {%- if _date != "" -%}{%- assign _qs_pa = _qs_pa | append: "?1+-+Snapshot+start+date=" | append: _e_date -%}{%- endif -%}
      {%- if _proj_name != "" -%}{%- if _qs_pa == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_pa = _qs_pa | append: _sep | append: "2+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
      {%- if _tu != "" -%}{%- if _qs_pa == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_pa = _qs_pa | append: _sep | append: "3+-+Throughput+size+unit=" | append: _e_tu -%}{%- endif -%}

      {%- assign _qs_oe = "" -%}
      {%- if _date != "" -%}{%- assign _qs_oe = _qs_oe | append: "?1+-+Request+completion+Time=" | append: _e_date -%}{%- endif -%}
      {%- if _proj_name != "" -%}{%- if _qs_oe == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_oe = _qs_oe | append: _sep | append: "2+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
      {%- if _bucket != "" -%}{%- if _qs_oe == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_oe = _qs_oe | append: _sep | append: "3+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
      {%- if _loc != "" -%}{%- if _qs_oe == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_oe = _qs_oe | append: _sep | append: "6+-+Location=" | append: _e_loc -%}{%- endif -%}
      {%- if _sclass != "" -%}{%- if _qs_oe == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_oe = _qs_oe | append: _sep | append: "7+-+Storage+class=" | append: _e_sclass -%}{%- endif -%}
      {%- if _su != "" -%}{%- if _qs_oe == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_oe = _qs_oe | append: _sep | append: "8+-+Size+unit=" | append: _e_su -%}{%- endif -%}

      {%- assign _qs_bra = "" -%}
      {%- if _date != "" -%}{%- assign _qs_bra = _qs_bra | append: "?1+-+Snapshot+Start+Time=" | append: _e_date -%}{%- endif -%}
      {%- if _proj_name != "" -%}{%- if _qs_bra == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_bra = _qs_bra | append: _sep | append: "2+-+Project+Name=" | append: _e_proj_name -%}{%- endif -%}
      {%- if _bucket != "" -%}{%- if _qs_bra == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_bra = _qs_bra | append: _sep | append: "3+-+Bucket+Name=" | append: _e_bucket -%}{%- endif -%}
      {%- if _loc != "" -%}{%- if _qs_bra == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_bra = _qs_bra | append: _sep | append: "4+-+Source+Location=" | append: _e_loc -%}{%- endif -%}
      {%- if _tu != "" -%}{%- if _qs_bra == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs_bra = _qs_bra | append: _sep | append: "6+-+Throughput+Size+Unit=" | append: _e_tu -%}{%- endif -%}

      {%- assign _s_r1_act = "display: inline-block; line-height: 1.25; padding: 10px 24px; margin: 0 2px; text-decoration: none; color: #1967d2; background-color: #e8f0fe; font-weight: 700; border-radius: 24px; letter-spacing: 0.2px; pointer-events: none; cursor: default;" -%}
      {%- assign _s_r1_inact = "display: inline-block; line-height: 1.25; padding: 10px 24px; margin: 0 2px; text-decoration: none; color: #5f6368; font-weight: 500; border-radius: 24px;" -%}
      {%- assign _s_r2_act = "display: inline-block; line-height: 1.25; padding: 8px 20px; margin: 0 8px; text-decoration: none; color: #1967d2; background-color: #e8f0fe; font-weight: 700; border-radius: 24px; letter-spacing: 0.2px; pointer-events: none; cursor: default;" -%}
      {%- assign _s_r2_inact = "display: inline-block; line-height: 1.25; padding: 8px 20px; margin: 0 8px; text-decoration: none; color: #5f6368; font-weight: 500; border-radius: 24px;" -%}
      <div style="width: 100%; box-sizing: border-box; white-space: normal; line-height: 1.25; font-family: 'Google Sans', Roboto, Arial, sans-serif; background-color: #ffffff; overflow: hidden;">
        <nav style="font-size: 18px; line-height: 1.25; font-weight: 500; text-align: center; padding: 12px 0; border-bottom: 1px solid #f1f3f4; background-color: #fff;">
          {%- if _active == "general" -%}<a style="{{ _s_r1_act }}" href="#">General Analysis</a>{%- else -%}<a style="{{ _s_r1_inact }}" href="/dashboards/{{ _model._name }}::general_analysis{{ _qs_ga }}">General Analysis</a>{%- endif -%}
          {%- if _active == "cost" -%}<a style="{{ _s_r1_act }}" href="#">Cost Management</a>{%- else -%}<a style="{{ _s_r1_inact }}" href="/dashboards/{{ _model._name }}::cost_management{{ _qs_cm }}">Cost Management</a>{%- endif -%}
          {%- if _active == "security" -%}<a style="{{ _s_r1_act }}" href="#">Security &amp; Compliance</a>{%- else -%}<a style="{{ _s_r1_inact }}" href="/dashboards/{{ _model._name }}::security_and_compliance{{ _qs_sc }}">Security &amp; Compliance</a>{%- endif -%}
          {%- if _active == "context" -%}<a style="{{ _s_r1_act }}" href="#">Context Catalog</a>{%- else -%}<a style="{{ _s_r1_inact }}" href="/dashboards/{{ _model._name }}::context_catalog{{ _qs_cc }}">Context Catalog</a>{%- endif -%}
        </nav>
        <nav style="font-size: 16px; line-height: 1.25; text-align: center; padding: 14px 0; background-color: #fff;">
          {%- if _active == "bucketactivity" -%}<a style="{{ _s_r2_act }}" href="#">Bucket Activity</a>{%- else -%}<a style="{{ _s_r2_inact }}" href="/dashboards/{{ _model._name }}::bucket_activity{{ _qs_ba }}">Bucket Activity</a>{%- endif -%}
          {%- if _active == "projectactivity" -%}<a style="{{ _s_r2_act }}" href="#">Project Activity</a>{%- else -%}<a style="{{ _s_r2_inact }}" href="/dashboards/{{ _model._name }}::project_activity{{ _qs_pa }}">Project Activity</a>{%- endif -%}
          {%- if _active == "objectevents" -%}<a style="{{ _s_r2_act }}" href="#">Object Events</a>{%- else -%}<a style="{{ _s_r2_inact }}" href="/dashboards/{{ _model._name }}::object_events{{ _qs_oe }}">Object Events</a>{%- endif -%}
          {%- if _active == "bucketregionactivity" -%}<a style="{{ _s_r2_act }}" href="#">Bucket Region Activity</a>{%- else -%}<a style="{{ _s_r2_inact }}" href="/dashboards/{{ _model._name }}::bucket_region_activity{{ _qs_bra }}">Bucket Region Activity</a>{%- endif -%}
        </nav>
      </div>
    ;;
  }

  dimension: next_button {
    label: "Next Dashboard Button"
    description: "Renders the bottom outlined Next navigation button linking to the next dashboard in sequence while preserving all applicable active filters."
    type: string
    sql: CONCAT('P:', ${TABLE}.resolved_project_ids, '||N:', ${TABLE}.resolved_project_names) ;;
    html:
      {%- assign _active = active_dashboard._parameter_value | default: "" | strip -%}
      {%- assign _parts = value | default: "P:||N:" | split: "||" -%}
      {%- assign _resolved_pids = _parts[0] | default: "" | remove_first: "P:" | strip -%}
      {%- assign _resolved_pnames = _parts[1] | default: "" | remove_first: "N:" | strip -%}

      {%- if dashboard_navigation.project_name_filter._is_filtered -%}
        {%- assign _pn_raw = _filters['dashboard_navigation.project_name_filter'] | default: "" | strip -%}
      {%- else -%}
        {%- assign _pn_raw = "" -%}
      {%- endif -%}
      {%- if dashboard_navigation.project_id_filter._is_filtered -%}
        {%- assign _pi_raw = _filters['dashboard_navigation.project_id_filter'] | default: "" | strip -%}
      {%- else -%}
        {%- assign _pi_raw = "" -%}
      {%- endif -%}
      {%- if _pn_raw != "" -%}{%- assign _proj_name = _pn_raw -%}{%- elsif _resolved_pnames != "" -%}{%- assign _proj_name = _resolved_pnames -%}{%- else -%}{%- assign _proj_name = "" -%}{%- endif -%}
      {%- if _pi_raw != "" -%}{%- assign _proj_id = _pi_raw -%}{%- elsif _resolved_pids != "" -%}{%- assign _proj_id = _resolved_pids -%}{%- else -%}{%- assign _proj_id = "" -%}{%- endif -%}

      {%- if dashboard_navigation.bucket_name_filter._is_filtered -%}{%- assign _bucket = _filters['dashboard_navigation.bucket_name_filter'] | default: "" | strip -%}{%- else -%}{%- assign _bucket = "" -%}{%- endif -%}
      {%- if dashboard_navigation.location_filter._is_filtered -%}
        {%- assign _loc_raw = _filters['dashboard_navigation.location_filter'] | default: "" | strip -%}
        {%- if _loc_raw == "Global" -%}{%- assign _loc = "" -%}{%- else -%}{%- assign _loc = _loc_raw -%}{%- endif -%}
      {%- else -%}{%- assign _loc = "" -%}{%- endif -%}
      {%- if dashboard_navigation.date_range_filter._is_filtered -%}{%- assign _date = _filters['dashboard_navigation.date_range_filter'] | default: "" | strip -%}{%- else -%}{%- assign _date = "" -%}{%- endif -%}
      {%- if dashboard_navigation.storage_class_filter._is_filtered -%}{%- assign _sclass = _filters['dashboard_navigation.storage_class_filter'] | default: "" | strip -%}{%- else -%}{%- assign _sclass = "" -%}{%- endif -%}

      {%- assign _su_raw = size_unit_param._parameter_value | default: "" | strip -%}
      {%- if size_unit_param._is_filtered and _su_raw != "" and _su_raw != "GiB" and _su_raw != "NULL" -%}{%- assign _su = _su_raw -%}{%- else -%}{%- assign _su = "" -%}{%- endif -%}
      {%- assign _tu_raw = throughput_size_unit_param._parameter_value | default: "" | strip -%}
      {%- if _active == "bucketregionactivity" -%}{%- assign _tu_src_default = "PiB" -%}{%- else -%}{%- assign _tu_src_default = "TiB" -%}{%- endif -%}
      {%- if throughput_size_unit_param._is_filtered and _tu_raw != "" and _tu_raw != _tu_src_default and _tu_raw != "NULL" -%}{%- assign _tu = _tu_raw -%}{%- else -%}{%- assign _tu = "" -%}{%- endif -%}

      {%- assign _e_proj_name = _proj_name | url_encode -%}
      {%- assign _e_proj_id = _proj_id | url_encode -%}
      {%- assign _e_bucket = _bucket | url_encode -%}
      {%- assign _e_loc = _loc | url_encode -%}
      {%- assign _e_date = _date | url_encode -%}
      {%- assign _e_sclass = _sclass | url_encode -%}
      {%- assign _e_su = _su | url_encode -%}
      {%- assign _e_tu = _tu | url_encode -%}

      {%- assign _target = "" -%}
      {%- assign _qs = "" -%}
      {%- case _active -%}
        {%- when "general" -%}
          {%- assign _target = "cost_management" -%}
          {%- if _proj_name != "" -%}{%- assign _qs = _qs | append: "?1+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
          {%- if _bucket != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "2+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
          {%- if _loc != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "3+-+Location=" | append: _e_loc -%}{%- endif -%}
          {%- if _su != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "4+-+Size+unit=" | append: _e_su -%}{%- endif -%}
        {%- when "cost" -%}
          {%- assign _target = "security_and_compliance" -%}
          {%- if _proj_name != "" -%}{%- assign _qs = _qs | append: "?1+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
          {%- if _bucket != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "2+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
          {%- if _su != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "3+-+Storage+size+unit=" | append: _e_su -%}{%- endif -%}
        {%- when "security" -%}
          {%- assign _target = "context_catalog" -%}
          {%- if _proj_id != "" -%}{%- assign _qs = _qs | append: "?1+-+Project+ID=" | append: _e_proj_id -%}{%- endif -%}
          {%- if _bucket != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "2+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
        {%- when "context", "datasetstatus" -%}
          {%- assign _target = "bucket_activity" -%}
          {%- if _date != "" -%}{%- assign _qs = _qs | append: "?1+-+Snapshot+start+date=" | append: _e_date -%}{%- endif -%}
          {%- if _proj_name != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "2+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
          {%- if _bucket != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "3+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
          {%- if _loc != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "4+-+Location=" | append: _e_loc -%}{%- endif -%}
        {%- when "bucketactivity" -%}
          {%- assign _target = "project_activity" -%}
          {%- if _date != "" -%}{%- assign _qs = _qs | append: "?1+-+Snapshot+start+date=" | append: _e_date -%}{%- endif -%}
          {%- if _proj_name != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "2+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
          {%- if _tu != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "3+-+Throughput+size+unit=" | append: _e_tu -%}{%- endif -%}
        {%- when "projectactivity" -%}
          {%- assign _target = "object_events" -%}
          {%- if _date != "" -%}{%- assign _qs = _qs | append: "?1+-+Request+completion+Time=" | append: _e_date -%}{%- endif -%}
          {%- if _proj_name != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "2+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
        {%- when "objectevents" -%}
          {%- assign _target = "bucket_region_activity" -%}
          {%- if _date != "" -%}{%- assign _qs = _qs | append: "?1+-+Snapshot+Start+Time=" | append: _e_date -%}{%- endif -%}
          {%- if _proj_name != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "2+-+Project+Name=" | append: _e_proj_name -%}{%- endif -%}
          {%- if _bucket != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "3+-+Bucket+Name=" | append: _e_bucket -%}{%- endif -%}
          {%- if _loc != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "4+-+Source+Location=" | append: _e_loc -%}{%- endif -%}
      {%- endcase -%}
      <div style="width: 100%; text-align: center; line-height: 1.25; font-family: 'Google Sans', Roboto, Arial, sans-serif;">
        <a href="/dashboards/{{ _model._name }}::{{ _target }}{{ _qs }}" style="display: inline-block; max-width: 100%; box-sizing: border-box; line-height: 1.25; padding: 8px 16px; border: 1px solid #828487; border-radius: 4px; color: #5f6368; background-color: #ffffff; font-size: 14px; font-weight: 500; text-decoration: none;">Next</a>
      </div>
    ;;
  }

  dimension: previous_button {
    label: "Previous Dashboard Button"
    description: "Renders the bottom outlined Previous navigation button linking to the previous dashboard in sequence while preserving all applicable active filters."
    type: string
    sql: CONCAT('P:', ${TABLE}.resolved_project_ids, '||N:', ${TABLE}.resolved_project_names) ;;
    html:
      {%- assign _active = active_dashboard._parameter_value | default: "" | strip -%}
      {%- assign _parts = value | default: "P:||N:" | split: "||" -%}
      {%- assign _resolved_pids = _parts[0] | default: "" | remove_first: "P:" | strip -%}
      {%- assign _resolved_pnames = _parts[1] | default: "" | remove_first: "N:" | strip -%}

      {%- if dashboard_navigation.project_name_filter._is_filtered -%}
        {%- assign _pn_raw = _filters['dashboard_navigation.project_name_filter'] | default: "" | strip -%}
      {%- else -%}
        {%- assign _pn_raw = "" -%}
      {%- endif -%}
      {%- if dashboard_navigation.project_id_filter._is_filtered -%}
        {%- assign _pi_raw = _filters['dashboard_navigation.project_id_filter'] | default: "" | strip -%}
      {%- else -%}
        {%- assign _pi_raw = "" -%}
      {%- endif -%}
      {%- if _pn_raw != "" -%}{%- assign _proj_name = _pn_raw -%}{%- elsif _resolved_pnames != "" -%}{%- assign _proj_name = _resolved_pnames -%}{%- else -%}{%- assign _proj_name = "" -%}{%- endif -%}
      {%- if _pi_raw != "" -%}{%- assign _proj_id = _pi_raw -%}{%- elsif _resolved_pids != "" -%}{%- assign _proj_id = _resolved_pids -%}{%- else -%}{%- assign _proj_id = "" -%}{%- endif -%}

      {%- if dashboard_navigation.bucket_name_filter._is_filtered -%}{%- assign _bucket = _filters['dashboard_navigation.bucket_name_filter'] | default: "" | strip -%}{%- else -%}{%- assign _bucket = "" -%}{%- endif -%}
      {%- if dashboard_navigation.location_filter._is_filtered -%}
        {%- assign _loc_raw = _filters['dashboard_navigation.location_filter'] | default: "" | strip -%}
        {%- if _loc_raw == "Global" -%}{%- assign _loc = "" -%}{%- else -%}{%- assign _loc = _loc_raw -%}{%- endif -%}
      {%- else -%}{%- assign _loc = "" -%}{%- endif -%}
      {%- if dashboard_navigation.date_range_filter._is_filtered -%}{%- assign _date = _filters['dashboard_navigation.date_range_filter'] | default: "" | strip -%}{%- else -%}{%- assign _date = "" -%}{%- endif -%}
      {%- if dashboard_navigation.storage_class_filter._is_filtered -%}{%- assign _sclass = _filters['dashboard_navigation.storage_class_filter'] | default: "" | strip -%}{%- else -%}{%- assign _sclass = "" -%}{%- endif -%}

      {%- assign _su_raw = size_unit_param._parameter_value | default: "" | strip -%}
      {%- if size_unit_param._is_filtered and _su_raw != "" and _su_raw != "GiB" and _su_raw != "NULL" -%}{%- assign _su = _su_raw -%}{%- else -%}{%- assign _su = "" -%}{%- endif -%}
      {%- assign _tu_raw = throughput_size_unit_param._parameter_value | default: "" | strip -%}
      {%- if _active == "bucketregionactivity" -%}{%- assign _tu_src_default = "PiB" -%}{%- else -%}{%- assign _tu_src_default = "TiB" -%}{%- endif -%}
      {%- if throughput_size_unit_param._is_filtered and _tu_raw != "" and _tu_raw != _tu_src_default and _tu_raw != "NULL" -%}{%- assign _tu = _tu_raw -%}{%- else -%}{%- assign _tu = "" -%}{%- endif -%}

      {%- assign _e_proj_name = _proj_name | url_encode -%}
      {%- assign _e_proj_id = _proj_id | url_encode -%}
      {%- assign _e_bucket = _bucket | url_encode -%}
      {%- assign _e_loc = _loc | url_encode -%}
      {%- assign _e_date = _date | url_encode -%}
      {%- assign _e_sclass = _sclass | url_encode -%}
      {%- assign _e_su = _su | url_encode -%}
      {%- assign _e_tu = _tu | url_encode -%}

      {%- assign _target = "" -%}
      {%- assign _qs = "" -%}
      {%- case _active -%}
        {%- when "cost" -%}
          {%- assign _target = "general_analysis" -%}
          {%- if _proj_name != "" -%}{%- assign _qs = _qs | append: "?1+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
          {%- if _bucket != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "2+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
          {%- if _loc != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "3+-+Location=" | append: _e_loc -%}{%- endif -%}
          {%- if _su != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "4+-+Storage+size+unit=" | append: _e_su -%}{%- endif -%}
        {%- when "security" -%}
          {%- assign _target = "cost_management" -%}
          {%- if _proj_name != "" -%}{%- assign _qs = _qs | append: "?1+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
          {%- if _bucket != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "2+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
          {%- if _su != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "4+-+Size+unit=" | append: _e_su -%}{%- endif -%}
        {%- when "context", "datasetstatus" -%}
          {%- assign _target = "security_and_compliance" -%}
          {%- if _proj_name != "" -%}{%- assign _qs = _qs | append: "?1+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
          {%- if _bucket != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "2+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
        {%- when "bucketactivity" -%}
          {%- assign _target = "context_catalog" -%}
          {%- if _proj_id != "" -%}{%- assign _qs = _qs | append: "?1+-+Project+ID=" | append: _e_proj_id -%}{%- endif -%}
          {%- if _bucket != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "2+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
          {%- if _loc != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "3+-+Location=" | append: _e_loc -%}{%- endif -%}
        {%- when "projectactivity" -%}
          {%- assign _target = "bucket_activity" -%}
          {%- if _date != "" -%}{%- assign _qs = _qs | append: "?1+-+Snapshot+start+date=" | append: _e_date -%}{%- endif -%}
          {%- if _proj_name != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "2+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
          {%- if _tu != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "5+-+Throughput+size+unit=" | append: _e_tu -%}{%- endif -%}
        {%- when "objectevents" -%}
          {%- assign _target = "project_activity" -%}
          {%- if _date != "" -%}{%- assign _qs = _qs | append: "?1+-+Snapshot+start+date=" | append: _e_date -%}{%- endif -%}
          {%- if _proj_name != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "2+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
        {%- when "bucketregionactivity" -%}
          {%- assign _target = "object_events" -%}
          {%- if _date != "" -%}{%- assign _qs = _qs | append: "?1+-+Request+completion+Time=" | append: _e_date -%}{%- endif -%}
          {%- if _proj_name != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "2+-+Project+name=" | append: _e_proj_name -%}{%- endif -%}
          {%- if _bucket != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "3+-+Bucket+name=" | append: _e_bucket -%}{%- endif -%}
          {%- if _loc != "" -%}{%- if _qs == "" -%}{%- assign _sep = "?" -%}{%- else -%}{%- assign _sep = "&" -%}{%- endif -%}{%- assign _qs = _qs | append: _sep | append: "6+-+Location=" | append: _e_loc -%}{%- endif -%}
      {%- endcase -%}
      <div style="width: 100%; text-align: center; line-height: 1.25; font-family: 'Google Sans', Roboto, Arial, sans-serif;">
        <a href="/dashboards/{{ _model._name }}::{{ _target }}{{ _qs }}" style="display: inline-block; max-width: 100%; box-sizing: border-box; line-height: 1.25; padding: 8px 16px; border: 1px solid #828487; border-radius: 4px; color: #5f6368; background-color: #ffffff; font-size: 14px; font-weight: 500; text-decoration: none;">Previous</a>
      </div>
    ;;
  }
}
