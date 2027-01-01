# -------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Feb 12, 2026
# Modified Date: Dec 16, 2026
# Purpose: A Dynamic Derived Table that calculates the total ingress/egress per bucket
#          based on the user's selected timeframe. Used as a source for "Percent of Total"
#          calculations in the Bucket Region Activity Explore.
# --------------------------------------------------------------------------
view: bucket_totals_summary {

  derived_table: {
    sql:
      SELECT
        name as bucket_name,
        SUM(CAST(responseBytes AS FLOAT64)) AS total_egress_bytes,
        SUM(CAST(requestBytes AS FLOAT64)) AS total_ingress_bytes
      FROM
        `@{PROJECT_ID}.@{BIGQUERY_DATASET}.bucket_region_activity_view`
      WHERE
        {% condition bucket_region_activity.snapshot_start_date %} snapshotStartTime {% endcondition %}
        AND {% condition bucket_region_activity.snapshot_end_date %} snapshotEndTime {% endcondition %}
        AND {% condition bucket_region_activity.snapshot_start_time %} snapshotStartTime {% endcondition %}
        AND {% condition bucket_region_activity.snapshot_end_time %} snapshotEndTime {% endcondition %}
      GROUP BY
        1
      ;;
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Primary Key -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: bucket_name {
    label: "Bucket name"
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.bucket_name ;;
    description: "The unique identifier for the bucket in this derived summary table. Used as the join key to connect these totals back to the main bucket region activity view."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: selected_total {
    hidden: yes
    label_from_parameter: bucket_region_activity.aggregate_function
    type: number
    sql:
      {% if bucket_region_activity.aggregate_function._parameter_value == 'total_data_egress' %}
        ${total_egress_bytes}
      {% elsif bucket_region_activity.aggregate_function._parameter_value == 'total_data_ingress' %}
        ${total_ingress_bytes}
      {% else %}
        ${total_egress_bytes}
      {% endif %} ;;
    html:
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = bucket_region_activity.throughput_size_unit._parameter_value %}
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
    description: "Dynamically selects the total bucket volume (Ingress or Egress) based on the user's parameter selection. This value serves as the denominator for the 'Traffic Percent' calculation."
  }

  dimension: total_egress_bytes {
    label: "Total data egress (bytes)"
    hidden: yes
    type: number
    sql:
      {% if bucket_region_activity.throughput_size_unit._parameter_value == "PiB" %}
        ${TABLE}.total_egress_bytes / POW(1024, 5)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "TiB" %}
        ${TABLE}.total_egress_bytes / POW(1024, 4)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "GiB" %}
        ${TABLE}.total_egress_bytes / POW(1024, 3)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.total_egress_bytes / POW(1024, 2)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "KiB" %}
        ${TABLE}.total_egress_bytes / 1024
      {% else %}
        ${TABLE}.total_egress_bytes
      {% endif %}
    ;;
    html:
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = bucket_region_activity.throughput_size_unit._parameter_value %}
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
    description: "The total volume of data egress (outbound traffic) for the entire bucket within the selected timeframe. This aggregated value serves as the denominator for calculating percentage shares of traffic by location."
  }

  dimension: total_ingress_bytes {
    label: "Total data ingress (bytes)"
    hidden: yes
    type: number
    sql:
      {% if bucket_region_activity.throughput_size_unit._parameter_value == "PiB" %}
        ${TABLE}.total_ingress_bytes / POW(1024, 5)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "TiB" %}
        ${TABLE}.total_ingress_bytes / POW(1024, 4)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "GiB" %}
        ${TABLE}.total_ingress_bytes / POW(1024, 3)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.total_ingress_bytes / POW(1024, 2)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "KiB" %}
        ${TABLE}.total_ingress_bytes / 1024
      {% else %}
        ${TABLE}.total_ingress_bytes
      {% endif %}
    ;;
    html:
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = bucket_region_activity.throughput_size_unit._parameter_value %}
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
    description: "The total volume of data ingress (inbound traffic) for the entire bucket within the selected timeframe. This aggregated value serves as the denominator for calculating percentage shares of traffic by location."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Aid Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: selected_measure {
    hidden: yes
    label_from_parameter: bucket_region_activity.aggregate_function
    type: number
    sql:
      {% if bucket_region_activity.aggregate_function._parameter_value == 'total_data_egress' %}
        ${total_data_egress}
      {% elsif bucket_region_activity.aggregate_function._parameter_value == 'total_data_ingress' %}
        ${total_data_ingress}
      {% else %}
        ${total_data_egress}
      {% endif %} ;;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = bucket_region_activity.throughput_size_unit._parameter_value %}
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
    drill_fields: [bucket_region_activity.detail*]
    description: "Dynamically switches between Total Egress and Total Ingress based on the user's parameter selection. Uses Pure Liquid IEC formatting on the Symmetric-Aggregate-safe numeric value so both per-bucket rows and Totals rows display exact sums without extra SQL columns."
  }

  measure: total_data_egress {
    label: "Total data egress"
    hidden: yes
    type: sum
    sql:
      {% if bucket_region_activity.throughput_size_unit._parameter_value == "PiB" %}
        ${TABLE}.total_egress_bytes / POW(1024, 5)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "TiB" %}
        ${TABLE}.total_egress_bytes / POW(1024, 4)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "GiB" %}
        ${TABLE}.total_egress_bytes / POW(1024, 3)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.total_egress_bytes / POW(1024, 2)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "KiB" %}
        ${TABLE}.total_egress_bytes / 1024
      {% else %}
        ${TABLE}.total_egress_bytes
      {% endif %}
    ;;
    html:
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = bucket_region_activity.throughput_size_unit._parameter_value %}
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
      {% endif %} ;;
    description: "The total volume of outbound data (Egress) for the bucket during the selected timeframe. Uses Looker Symmetric Aggregates (SUM_DISTINCT) with Pure Liquid IEC formatting so per-bucket rows, rollups, and Totals rows all stay exact."
  }

  measure: total_data_ingress {
    label: "Total data ingress"
    hidden: yes
    type: sum
    sql:
      {% if bucket_region_activity.throughput_size_unit._parameter_value == "PiB" %}
        ${TABLE}.total_ingress_bytes / POW(1024, 5)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "TiB" %}
        ${TABLE}.total_ingress_bytes / POW(1024, 4)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "GiB" %}
        ${TABLE}.total_ingress_bytes / POW(1024, 3)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "MiB" %}
        ${TABLE}.total_ingress_bytes / POW(1024, 2)
      {% elsif bucket_region_activity.throughput_size_unit._parameter_value == "KiB" %}
        ${TABLE}.total_ingress_bytes / 1024
      {% else %}
        ${TABLE}.total_ingress_bytes
      {% endif %}
    ;;
    html:
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = bucket_region_activity.throughput_size_unit._parameter_value %}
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
      {% endif %} ;;
    description: "The total volume of inbound data (Ingress) for the bucket during the selected timeframe. Uses Looker Symmetric Aggregates (SUM_DISTINCT) with Pure Liquid IEC formatting so per-bucket rows, rollups, and Totals rows all stay exact."
  }

}
