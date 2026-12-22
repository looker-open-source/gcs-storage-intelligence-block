# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Dec 15, 2026
# Modified Date: Dec 15, 2026
# Purpose: Liquid-filtered auxiliary derived table ranking buckets by latest-snapshot storage size and object count for definitive Top-N historical trend pivots.
# --------------------------------------------------------------------------

view: bucket_history_top_rank_aux {
  label: "Top Buckets Rank (Aux)"

  derived_table: {
    sql:
      WITH filtered_history AS (
        SELECT DISTINCT
          h.snapshotTime,
          h.name,
          h.timeCreated,
          h.location,
          h.project,
          h.storageClass,
          h.objectCount,
          h.totalSize,
          h.metageneration
        FROM `@{PROJECT_ID}.@{BIGQUERY_DATASET}.bucket_attributes_view` AS h
        {% if project_attributes.project_id._is_filtered or project_attributes.project_name._is_filtered or project_attributes.project._is_filtered %}
        LEFT JOIN (
          SELECT DISTINCT id, name, number
          FROM `@{PROJECT_ID}.@{BIGQUERY_DATASET}.project_attributes_view`
        ) AS p
          ON CAST(h.project AS STRING) = CAST(p.number AS STRING)
        {% endif %}
        WHERE
          {% condition bucket_attributes_history.bucket_name %} h.name {% endcondition %}
          AND {% condition bucket_attributes_history.location %} h.location {% endcondition %}
          AND {% condition bucket_attributes_history.storage_class %} h.storageClass {% endcondition %}
          AND {% condition bucket_attributes_history.project %} CAST(h.project AS STRING) {% endcondition %}
          AND {% condition bucket_attributes_history.snapshot_date %} h.snapshotTime {% endcondition %}
          AND {% condition bucket_attributes_history.snapshot_time %} h.snapshotTime {% endcondition %}
          AND {% condition bucket_attributes_history.snapshot_week %} h.snapshotTime {% endcondition %}
          AND {% condition bucket_attributes_history.snapshot_month %} h.snapshotTime {% endcondition %}
          AND {% condition bucket_attributes_history.snapshot_quarter %} h.snapshotTime {% endcondition %}
          AND {% condition bucket_attributes_history.snapshot_year %} h.snapshotTime {% endcondition %}
          {% if project_attributes.project_id._is_filtered %}
          AND {% condition project_attributes.project_id %} p.id {% endcondition %}
          {% endif %}
          {% if project_attributes.project_name._is_filtered %}
          AND {% condition project_attributes.project_name %} p.name {% endcondition %}
          {% endif %}
          {% if project_attributes.project._is_filtered %}
          AND {% condition project_attributes.project %} CAST(p.number AS STRING) {% endcondition %}
          {% endif %}
      ),
      latest_per_bucket AS (
        SELECT
          name AS bucket_name,
          MAX(snapshotTime) AS max_snapshot_time
        FROM filtered_history
        GROUP BY 1
      ),
      latest_bucket_totals AS (
        SELECT
          fh.name AS bucket_name,
          COALESCE(SUM(fh.totalSize), 0) AS latest_total_size_bytes,
          COALESCE(SUM(fh.objectCount), 0) AS latest_object_count
        FROM filtered_history AS fh
        INNER JOIN latest_per_bucket AS lpb
          ON fh.name = lpb.bucket_name
          AND fh.snapshotTime = lpb.max_snapshot_time
        GROUP BY 1
      )
      SELECT
        bucket_name,
        latest_total_size_bytes,
        latest_object_count,
        DENSE_RANK() OVER (ORDER BY latest_total_size_bytes DESC, bucket_name ASC) AS storage_rank,
        DENSE_RANK() OVER (ORDER BY latest_object_count DESC, bucket_name ASC) AS object_count_rank
      FROM latest_bucket_totals ;;
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Primary Key -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: bucket_name {
    label: "Ranked bucket name"
    hidden: yes
    primary_key: yes
    type: string
    sql: ${TABLE}.bucket_name ;;
    description: "Primary key linking each bucket's latest-snapshot rank back to bucket_attributes_history."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: latest_object_count {
    hidden: yes
    label: "Latest snapshot object count"
    type: number
    value_format_name: dynamic_thousands
    sql: ${TABLE}.latest_object_count ;;
    description: "Total object count for this bucket on its most recent snapshot within the active Explore filters."
  }

  dimension: latest_total_size_bytes {
    label: "Latest snapshot storage size (bytes)"
    hidden: yes
    type: number
    sql: ${TABLE}.latest_total_size_bytes ;;
    description: "Raw total storage bytes for this bucket on its most recent snapshot within the active Explore filters."
  }

  dimension: object_count_rank {
    hidden: yes
    label: "Bucket rank by object count"
    type: number
    value_format: "0"
    sql: ${TABLE}.object_count_rank ;;
    description: "Definitive dense rank (1 = highest object count) computed on each bucket's most recent snapshot after applying all active Explore filters."
  }

  dimension: storage_rank {
    hidden: yes
    label: "Bucket rank by storage size"
    type: number
    value_format: "0"
    sql: ${TABLE}.storage_rank ;;
    description: "Definitive dense rank (1 = largest storage size) computed on each bucket's most recent snapshot after applying all active Explore filters. Use <= 10 to pivot the true Top 10 largest buckets without alphabetical truncation."
  }
}
