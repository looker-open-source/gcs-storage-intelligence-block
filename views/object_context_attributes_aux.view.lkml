# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Dec 11, 2026
# Modified Date: Dec 16, 2026
# Purpose: On-demand auxiliary derived table enriching strictly context-bearing objects with storage size, storage class, encryption, status, and public access metadata from object_attributes_latest_snapshot_view.
# --------------------------------------------------------------------------

view: object_context_attributes_aux {

  derived_table: {
    sql:
      SELECT
        CONCAT(
          COALESCE(CAST(c.project AS STRING), ''), '_',
          COALESCE(c.bucket, ''), '_',
          COALESCE(c.name, ''), '_',
          COALESCE(CAST(c.generation AS STRING), '')
        ) AS primary_key,
        c.bucket AS bucket_name,
        c.name AS object_name,
        a.size AS object_size_bytes,
        a.storageClass AS storage_class,
        a.encryptionType AS encryption_type,
        a.securityInsights.publicAccessInsight.readPublicAccess AS read_public_access,
        a.securityInsights.publicAccessInsight.writePublicAccess AS write_public_access,
        CASE
          WHEN a.generation IS NULL THEN 'Unknown'
          WHEN a.timeDeleted IS NOT NULL AND a.softDeleteTime IS NULL THEN 'Noncurrent'
          WHEN a.timeDeleted IS NOT NULL AND a.softDeleteTime IS NOT NULL THEN 'Soft-deleted'
          ELSE 'Live'
        END AS object_status
      FROM `@{PROJECT_ID}.@{BIGQUERY_DATASET}.object_contexts_catalog_view` AS c
      LEFT JOIN (
        SELECT
          project,
          bucket,
          name,
          generation,
          size,
          storageClass,
          encryptionType,
          securityInsights,
          timeDeleted,
          softDeleteTime
        FROM `@{PROJECT_ID}.@{BIGQUERY_DATASET}.object_attributes_latest_snapshot_view`
        WHERE
          {% condition object_contexts_catalog.bucket_name %} bucket {% endcondition %}
          AND {% condition object_contexts_catalog.location %} location {% endcondition %}
          AND {% condition object_contexts_catalog.project %} CAST(project AS STRING) {% endcondition %}
      ) AS a
        ON c.project = a.project
        AND c.bucket = a.bucket
        AND c.name = a.name
        AND c.generation = a.generation
      WHERE
        {% condition object_contexts_catalog.bucket_name %} c.bucket {% endcondition %}
        AND {% condition object_contexts_catalog.location %} c.location {% endcondition %}
        AND {% condition object_contexts_catalog.project %} CAST(c.project AS STRING) {% endcondition %}
      ;;
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Primary Key -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: primary_key {
    label: "Primary key"
    hidden: yes
    primary_key: yes
    type: string
    sql: ${TABLE}.primary_key ;;
    description: "Composite primary key matching object_contexts_catalog.primary_key (project, bucket, object name, generation) so Looker joins 1:1 strictly for context-tagged objects."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: bucket_name {
    label: "Tagged bucket name"
    hidden: yes
    type: string
    sql: ${TABLE}.bucket_name ;;
    description: "Hidden bucket name carried from object_contexts_catalog_view inside the auxiliary enrichment table."
  }

  dimension: encryption_type {
    label: "Tagged object encryption (raw)"
    hidden: yes
    type: string
    sql: ${TABLE}.encryption_type ;;
    description: "Raw encryption type code (GMEK, CMEK, CSEK) for context-tagged objects."
  }

  dimension: encryption_type_formatted {
    hidden: yes
    label: "Tagged object encryption"
    type: string
    sql:
      CASE
        WHEN ${encryption_type} = 'GMEK' THEN 'Google-managed (GMEK)'
        WHEN ${encryption_type} = 'CMEK' THEN 'Customer-managed (CMEK)'
        WHEN ${encryption_type} = 'CSEK' THEN 'Customer-supplied (CSEK)'
        ELSE COALESCE(${encryption_type}, 'Unknown')
      END ;;
    description: "Human-readable encryption classification (GMEK, CMEK, CSEK) specifically for objects that carry object contexts."
  }

  dimension: object_name {
    label: "Tagged object name"
    hidden: yes
    type: string
    sql: ${TABLE}.object_name ;;
    description: "Hidden object name carried from object_contexts_catalog_view inside the auxiliary enrichment table."
  }

  dimension: object_size_bytes {
    hidden: yes
    label: "Tagged object size (GiB)"
    type: number
    value_format: "#,##0.00"
    sql: CAST(${TABLE}.object_size_bytes AS FLOAT64) / POW(1024, 3) ;;
    html:
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign b = value | times: 1073741824.0 %}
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
    description: "Storage size of this context-tagged object, formatted automatically in IEC units (B to PiB) for UI tables and in GiB for exports."
  }

  dimension: object_status {
    hidden: yes
    label: "Tagged object status"
    type: string
    sql: ${TABLE}.object_status ;;
    description: "Lifecycle status (Live, Noncurrent, Soft-deleted, Unknown) specifically for objects that carry object contexts."
  }

  dimension: read_public_access {
    hidden: yes
    label: "Tagged object read public access"
    type: string
    sql: ${TABLE}.read_public_access ;;
    html:
      {% if value == 'PUBLIC' %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FEF7E0;color:#9A5B00;border:1px solid #F9AB00;">{{ rendered_value }}</span>
      {% elsif value == 'NOT_PUBLIC' %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:500;background-color:#F1F3F4;color:#5F6368;border:1px solid #DADCE0;">{{ rendered_value }}</span>
      {% else %}
        <span>{{ rendered_value }}</span>
      {% endif %} ;;
    description: "Public readability status (PUBLIC or NOT_PUBLIC) specifically for context-tagged objects, styled with WCAG-compliant amber/neutral alert pills."
  }

  dimension: storage_class {
    hidden: yes
    label: "Tagged object storage class"
    type: string
    sql: ${TABLE}.storage_class ;;
    description: "Storage class (STANDARD, NEARLINE, COLDLINE, ARCHIVE, RAPID) specifically for objects that carry object contexts."
  }

  dimension: write_public_access {
    hidden: yes
    label: "Tagged object write public access"
    type: string
    sql: ${TABLE}.write_public_access ;;
    html:
      {% if value == 'PUBLIC' %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FCE8E6;color:#C5221F;border:1px solid #EA4335;">{{ rendered_value }}</span>
      {% elsif value == 'NOT_PUBLIC' %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:500;background-color:#F1F3F4;color:#5F6368;border:1px solid #DADCE0;">{{ rendered_value }}</span>
      {% else %}
        <span>{{ rendered_value }}</span>
      {% endif %} ;;
    description: "Public writability status (PUBLIC or NOT_PUBLIC) specifically for context-tagged objects, styled with WCAG-compliant alert pills."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Aid Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: total_tagged_storage_size {
    hidden: yes
    label: "Total tagged storage size"
    type: sum
    value_format: "#,##0.00"
    sql: CAST(${TABLE}.object_size_bytes AS FLOAT64) / POW(1024, 3) ;;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign b = value | times: 1073741824.0 %}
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
    drill_fields: [
      project_attributes.project_id,
      object_contexts_catalog.bucket_name,
      object_contexts_catalog.object_name,
      object_contexts_catalog.context_keys_summary,
      storage_class,
      read_public_access,
      total_tagged_storage_size
    ]
    description: "Cumulative storage size specifically across objects that have one or more context annotations attached. Uses Symmetric-Aggregate-safe type: sum with Pure Liquid IEC formatting (zero extra SQL columns)."
  }
}
