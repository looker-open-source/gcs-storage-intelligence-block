# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: March 24, 2025
# Modified Date: Dec 16, 2026
# Purpose: Contains information about the Object Attributes View Table inside the Storage Intelligence linked Dataset.
# --------------------------------------------------------------------------
view: object_attributes {

  sql_table_name: `@{PROJECT_ID}.@{BIGQUERY_DATASET}.object_attributes_latest_snapshot_view` ;;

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
        COALESCE(CAST(${TABLE}.snapshotTime AS STRING), ''), '_',
        COALESCE(CAST(${TABLE}.generation AS STRING), ''), '_',
        COALESCE(${TABLE}.bucket, ''), '_',
        COALESCE(${TABLE}.name, ''), '_',
        COALESCE(${TABLE}.location, ''), '_',
        COALESCE(CAST(${TABLE}.project AS STRING), ''), '_',
        COALESCE(CAST(${TABLE}.timeCreated AS STRING), '')
      ) ;;
    description: "A hidden, null-safe composite primary key used to uniquely identify object snapshot records. It deterministically concatenates snapshot time, generation, bucket, name, location, project, and time created using COALESCE."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: bucket_name {
    label: "Bucket name"
    type: string
    sql: ${TABLE}.bucket ;;
    drill_fields: [folder, storage_class, object_encryption_type_formatted]
    link: {
      label: "Open Bucket in Google Cloud Console"
      url: "https://console.cloud.google.com/storage/browser/{{ value | encode_uri }}{% if project_attributes.project_id._is_selected and project_attributes.project_id._value != blank %}?project={{ project_attributes.project_id._value | url_encode }}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    link: {
      label: "[Object Level] List Top 100 Objects in This Bucket"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_attributes?fields=project_attributes.project_id,object_attributes.bucket_name,object_attributes.object_name,object_attributes.storage_class,object_attributes.object_encryption_type_formatted,object_attributes.read_public_access,object_attributes.size&f[object_attributes.bucket_name]={{ value | replace: '_', '^_' | url_encode }}{% if read_public_access._is_selected and read_public_access._value != blank %}&f[object_attributes.read_public_access]={{ read_public_access._value | url_encode }}{% elsif _filters['object_attributes.read_public_access'] != blank %}&f[object_attributes.read_public_access]={{ _filters['object_attributes.read_public_access'] | url_encode }}{% endif %}{% if write_public_access._is_selected and write_public_access._value != blank %}&f[object_attributes.write_public_access]={{ write_public_access._value | url_encode }}{% elsif _filters['object_attributes.write_public_access'] != blank %}&f[object_attributes.write_public_access]={{ _filters['object_attributes.write_public_access'] | url_encode }}{% endif %}{% if storage_class._is_selected and storage_class._value != blank %}&f[object_attributes.storage_class]={{ storage_class._value | url_encode }}{% elsif _filters['object_attributes.storage_class'] != blank %}&f[object_attributes.storage_class]={{ _filters['object_attributes.storage_class'] | url_encode }}{% endif %}{% if object_encryption_type_formatted._is_selected and object_encryption_type_formatted._value != blank %}&f[object_attributes.object_encryption_type_formatted]={{ object_encryption_type_formatted._value | url_encode }}{% elsif _filters['object_attributes.object_encryption_type_formatted'] != blank %}&f[object_attributes.object_encryption_type_formatted]={{ _filters['object_attributes.object_encryption_type_formatted'] | url_encode }}{% endif %}{% if object_status._is_selected and object_status._value != blank %}&f[object_attributes.object_status]={{ object_status._value | url_encode }}{% elsif _filters['object_attributes.object_status'] != blank %}&f[object_attributes.object_status]={{ _filters['object_attributes.object_status'] | url_encode }}{% endif %}{% if object_retention_profile._is_selected and object_retention_profile._value != blank %}&f[object_attributes.object_retention_profile]={{ object_retention_profile._value | url_encode }}{% elsif _filters['object_attributes.object_retention_profile'] != blank %}&f[object_attributes.object_retention_profile]={{ _filters['object_attributes.object_retention_profile'] | url_encode }}{% endif %}&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "[Bucket Level] Explore Bucket Configuration & Security"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_attributes?fields=bucket_attributes.bucket_name,bucket_attributes.location,bucket_attributes.storage_class,bucket_attributes.public_access_prevention,bucket_attributes.uniform_bucket_level_access_status,bucket_attributes.bucket_default_encryption,bucket_attributes.total_storage_size&f[bucket_attributes.bucket_name]={{ value | url_encode }}&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Explore Bucket Activity & 429 Errors"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/bucket_activity?fields=bucket_activity.snapshot_start_date,bucket_activity.bucket_name,bucket_activity.total_requests,bucket_activity.total_429_error_responses,bucket_activity.error_rate,bucket_activity.total_data_egress&f[bucket_activity.bucket_name]={{ value | url_encode }}&sorts=bucket_activity.snapshot_start_date+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Explore Recent Object Events for Bucket"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.response_status,object_events.error_reason,object_events.request_processing_time&f[object_events.bucket_name]={{ value | url_encode }}&sorts=object_events.request_completion_time+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The unique name of the Google Cloud Storage (GCS) bucket where the object resides."
  }

  dimension: component_count {
    label: "Component count"
    type: number
    sql: ${TABLE}.componentCount ;;
    description: "The total count of non-composite objects that contributed to the current composite object."
  }

  dimension: content_disposition {
    label: "Content disposition"
    type: string
    sql: ${TABLE}.contentDisposition ;;
    description: "The Content-Disposition header of the object."
  }

  dimension: content_encoding {
    label: "Content encoding"
    type: string
    sql: ${TABLE}.contentEncoding ;;
    description: "The Content-Encoding header of the object."
  }

  dimension: content_language {
    label: "Content language"
    type: string
    sql: ${TABLE}.contentLanguage ;;
    description: "The Content-Language header of the object."
  }

  dimension: content_type {
    group_label: "Content type"
    type: string
    sql: ${TABLE}.contentType ;;
    description: "The Content-Type header of the object. Objects without a specified Content-Type are served as application/octet-stream."
  }

  dimension: crc32c {
    label: "CRC32C"
    type: number
    sql: ${TABLE}.crc32c ;;
    description: "CRC32c checksum (RFC 4960, Appendix B), base64-encoded in big-endian byte order."
  }

  dimension: encryption_type {
    label: "Encryption type (default)"
    type: string
    hidden: yes
    sql: ${TABLE}.encryptionType ;;
    description: "The raw encryption type code applied to the object (GMEK, CMEK, or CSEK)."
  }

  dimension: etag {
    label: "Entity tag"
    type: string
    sql: ${TABLE}.etag ;;
    description: "The HTTP 1.1 Entity tag (ETag) for the object, a unique identifier used for cache validation and conditional requests."
  }

  dimension: event_based_hold {
    label: "Has event based hold policies?"
    type: yesno
    sql: ${TABLE}.eventBasedHold ;;
    description: "A boolean value indicating if the object is currently under an event-based hold."
  }

  dimension: generation {
    label: "Generation"
    type: string
    sql: CAST(${TABLE}.generation AS STRING) ;;
    description: "A unique identifier for each object's version, present regardless of the bucket's versioning configuration."
  }

  dimension: location {
    label: "Location"
    type: string
    sql: ${TABLE}.location ;;
    drill_fields: [project_attributes.project_id, bucket_name]
    description: "The region or multi-region location of the source Google Cloud Storage (GCS) object."
  }

  dimension: md5_hash {
    label: "MD5 hash"
    type: string
    sql: ${TABLE}.md5Hash ;;
    description: "The base64-encoded MD5 hash of the object's data. This field is omitted for composite objects."
  }

  dimension: media_link {
    label: "Media link"
    type: string
    sql: ${TABLE}.mediaLink ;;
    description: "A raw JSON REST API download URL for the object's data (requires OAuth2 Bearer authentication; use Object Name -> Open Object in Google Cloud Console for browser access)."
  }

  dimension: metageneration {
    label: "Metageneration"
    type: string
    sql: CAST(${TABLE}.metageneration AS STRING) ;;
    description: "The metadata version (metageneration) for this object's current generation. It is used for preconditions and metadata change detection, and is specific to the object's generation."
  }

  dimension: object_age {
    label: "Object age (days)"
    type: number
    sql: DATE_DIFF(CURRENT_DATE(), DATE(${TABLE}.timeCreated), DAY) ;;
    description: "The date difference between the current date and the object's created date in days."
  }

  dimension: object_name {
    label: "Object name"
    type: string
    sql: ${TABLE}.name ;;
    link: {
      label: "Open Object in Google Cloud Console"
      url: "{% if bucket_name._is_selected %}https://console.cloud.google.com/storage/browser/_details/{{ bucket_name._value | encode_uri }}/{{ value | encode_uri }}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}?project={{ project_attributes.project_id._value | url_encode }}{% endif %}{% endif %}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    link: {
      label: "Inspect Recent Events for This Object (Object Events)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_events?fields=object_events.request_completion_time,object_events.bucket_name,object_events.object_name,object_events.request_operation,object_events.response_status,object_events.error_reason,object_events.request_processing_time&f[object_events.object_name]={{ value | url_encode }}&sorts=object_events.request_completion_time+desc&limit=100{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_events.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['object_attributes.bucket_name'] != blank %}&f[object_events.bucket_name]={{ _filters['object_attributes.bucket_name'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "Inspect Object Contexts (Object Contexts Catalog)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}/explore/{{ _model._name }}/object_contexts_catalog?fields=object_contexts_catalog.bucket_name,object_contexts_catalog.object_name,object_contexts_catalog__contexts.key,object_contexts_catalog__contexts.value,object_contexts_catalog__contexts.context_creation_time&f[object_contexts_catalog.object_name]={{ value | url_encode }}&limit=100{% if bucket_name._is_selected %}{% if bucket_name._value != blank %}&f[object_contexts_catalog.bucket_name]={{ bucket_name._value | url_encode }}{% endif %}{% elsif _filters['object_attributes.bucket_name'] != blank %}&f[object_contexts_catalog.bucket_name]={{ _filters['object_attributes.bucket_name'] | url_encode }}{% endif %}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "The name of the Google Cloud Storage (GCS) object from which data is being sourced."
  }

  dimension: project {
    label: "Project number"
    type: string
    sql: CAST(${TABLE}.project AS STRING) ;;
    drill_fields: [bucket_name, storage_class]
    description: "The Google Cloud project number associated with the project that contains the bucket."
  }

  dimension: read_public_access {
    label: "Read public access"
    type: string
    sql: ${TABLE}.securityInsights.publicAccessInsight.readPublicAccess ;;
    html:
      {% if value == 'PUBLIC' %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FEF7E0;color:#9A5B00;border:1px solid #F9AB00;">{{ rendered_value }}</span>
      {% elsif value == 'NOT_PUBLIC' %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:500;background-color:#F1F3F4;color:#5F6368;border:1px solid #DADCE0;">{{ rendered_value }}</span>
      {% else %}
        <span>{{ rendered_value }}</span>
      {% endif %} ;;
    description: "The public readability status of the object, styled with WCAG-compliant alert pills (amber for PUBLIC read exposure, neutral gray for NOT_PUBLIC)."
  }

  dimension: retain_until_time_lock_status {
    label: "Retain until time lock status"
    type: string
    sql: ${TABLE}.retainUntilTimeLockStatus ;;
    description: "The lock status of the object's retention period ('LOCKED' or 'UNLOCKED'). When locked, the object cannot be deleted or replaced, and the retention period cannot be shortened until the retain-until time has passed."
  }

  dimension: self_link {
    label: "Self link"
    type: string
    sql: ${TABLE}.selfLink ;;
    description: "A raw JSON REST API metadata URL linking directly to this specific object (requires OAuth2 Bearer authentication; use Object Name -> Open Object in Google Cloud Console for browser access)."
  }

  dimension: size {
    label: "Object size"
    type: number
    value_format: "#,##0.00"
    sql:
      {% if size_unit._parameter_value == "PiB" %}
        ${TABLE}.size / POW(1024, 5)
      {% elsif size_unit._parameter_value == "TiB" %}
        ${TABLE}.size / POW(1024, 4)
      {% elsif size_unit._parameter_value == "GiB" %}
        ${TABLE}.size / POW(1024, 3)
      {% elsif size_unit._parameter_value == "MiB" %}
        ${TABLE}.size / POW(1024, 2)
      {% elsif size_unit._parameter_value == "KiB" %}
        ${TABLE}.size / 1024
      {% else %}
        ${TABLE}.size
      {% endif %};;
    html:
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = size_unit._parameter_value %}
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
    description: "This dimension shows the object's size, automatically using the best unit (KiB, MiB, etc.) in Looker. For CSV or Sheets downloads, select your preferred unit with the 'Size Unit' parameter."
  }

  dimension: storage_class {
    label: "Storage class"
    type: string
    sql: ${TABLE}.storageClass ;;
    drill_fields: [bucket_name, location]
    description: "The storage class of a Google Cloud Storage (GCS) object. It can be Standard, Nearline, Coldline, Archive or Rapid."
  }

  dimension: temporary_hold {
    label: "Has temporary hold policies?"
    type: yesno
    sql: ${TABLE}.temporaryHold ;;
    description: "A boolean value indicating if the object is currently under a temporary hold."
  }

  dimension: write_public_access {
    label: "Write public access"
    type: string
    sql: ${TABLE}.securityInsights.publicAccessInsight.writePublicAccess ;;
    html:
      {% if value == 'PUBLIC' %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:600;background-color:#FCE8E6;color:#C5221F;border:1px solid #EA4335;">{{ rendered_value }}</span>
      {% elsif value == 'NOT_PUBLIC' %}
        <span style="display:inline-block;padding:2px 8px;border-radius:12px;font-weight:500;background-color:#F1F3F4;color:#5F6368;border:1px solid #DADCE0;">{{ rendered_value }}</span>
      {% else %}
        <span>{{ rendered_value }}</span>
      {% endif %} ;;
    description: "Indicates the public writability status of an object, styled with WCAG-compliant alert pills (red for PUBLIC exposure, neutral gray for NOT_PUBLIC)."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Extra Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension: content_type_prefix {
    group_label: "Content type"
    type: string
    sql: REGEXP_EXTRACT(${TABLE}.contentType, r'^([^\\/]*)/[^\\/]*') ;;
    drill_fields: [content_type_suffix, content_type, file_extension]
    description: "The primary media type, also known as the main type, in a Content-Type header. It provides a high-level classification of the data, enabling applications to understand the general format of the content. (e.g., text, image, audio, video, application)."
  }

  dimension: content_type_suffix {
    group_label: "Content type"
    label: "Content type suffix"
    type: string
    sql: UPPER(REGEXP_EXTRACT(${TABLE}.contentType,r'^[^\\/]*/([^\\/]*)')) ;;
    description: "The subtype in a Content-Type header specifies a more detailed format within the main type's category, providing finer-grained information about the data's structure and encoding."
  }

  dimension: days_until_expiration{
    label: "Days until expiration"
    type: number
    sql:
      CASE
        WHEN DATE_DIFF(DATE(${TABLE}.retentionExpirationTime), DATE(CURRENT_DATE()), DAY) > 0
          THEN DATE_DIFF(DATE(${TABLE}.retentionExpirationTime), DATE(CURRENT_DATE()), DAY)
        WHEN DATE_DIFF(DATE(${TABLE}.retentionExpirationTime), DATE(CURRENT_DATE()), DAY) <= 0
        THEN 0
      END;;
    description: "This dimension presents the number of days until the object reaches its minimum retention expiration, allowing for deletion."
  }

  dimension: days_until_hard_deletion {
    label: "Days until hard deletion"
    type: number
    sql:
      CASE
        WHEN DATE_DIFF(DATE(${TABLE}.hardDeleteTime), DATE(CURRENT_DATE()), DAY) > 0
          THEN DATE_DIFF(DATE(${TABLE}.hardDeleteTime), DATE(CURRENT_DATE()), DAY)
        WHEN DATE_DIFF(DATE(${TABLE}.hardDeleteTime), DATE(CURRENT_DATE()), DAY) <= 0
        THEN 0
      END;;
    description: "This numerical dimension displays the remaining days until soft-deleted objects are permanently removed."
  }

  dimension: file_extension {
    label: "File extension"
    type: string
    sql: UPPER(REGEXP_EXTRACT(${TABLE}.name, r'([^.]+)$')) ;;
    description: "This field provides the object's file extension, which is the suffix of the file name appearing after the final period."
  }

  dimension: folder {
    label: "Folder"
    type: string
    sql: COALESCE(REGEXP_EXTRACT(${TABLE}.name,r'^([^\/]*\/).*'), '-') ;;
    drill_fields: [object_name]
    link: {
      label: "Open Prefix in Google Cloud Console"
      url: "{% assign _proj_q = '' %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}{% assign _proj_q = project_attributes.project_id._value | url_encode | prepend: '?project=' %}{% endif %}{% endif %}{% if bucket_name._is_selected %}{% if bucket_name._value != blank and value != '-' and value != blank %}https://console.cloud.google.com/storage/browser/{{ bucket_name._value | encode_uri }}/{{ value | encode_uri | replace: '%2F', '/' }}{{ _proj_q }}{% endif %}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    description: "Indicates if the object resides within a directory structure. The folder represents the object's immediate parent directory."
  }

  dimension: has_no_retention {
    label: "Has no retention expiration?"
    type: yesno
    hidden: yes
    sql: ${TABLE}.retentionExpirationTime IS NULL ;;
    description: "Indicates whether the object lacks a retention expiration time (meaning no retention policy applies to it)."
  }

  dimension: inside_a_folder {
    label: "Is object inside a folder?"
    type: yesno
    sql:  IF(${folder} = '-', FALSE, TRUE);;
    description: "A boolean flag denoting the object's presence within a directory hierarchy."
  }

  dimension: is_retention_active {
    label: "Is retention active?"
    type: yesno
    hidden: yes
    sql: ${TABLE}.retentionExpirationTime > CURRENT_TIMESTAMP() ;;
    description: "Indicates whether the object's retention period is currently active (expiration time is in the future)."
  }

  dimension: is_retention_expired {
    label: "Is retention expired?"
    type: yesno
    hidden: yes
    sql: ${TABLE}.retentionExpirationTime <= CURRENT_TIMESTAMP() ;;
    description: "Indicates whether the object's retention period has passed (expiration time is in the past)."
  }

  dimension: live_objects {
    label: "Is object Live?"
    hidden: no
    type: yesno
    sql: ${object_status} = 'Live' ;;
    description: "A boolean flag denoting if the object is live."
  }

  dimension: object_encryption_type_formatted {
    label: "Encryption type"
    type: string
    sql:
          CASE
            WHEN ${encryption_type} = 'GMEK' THEN 'Google-managed (GMEK)'
            WHEN ${encryption_type} = 'CMEK' THEN 'Customer-managed (CMEK)'
            WHEN ${encryption_type} = 'CSEK' THEN 'Customer-supplied (CSEK)'
            ELSE ${encryption_type}
          END ;;
    drill_fields: [bucket_name, storage_class]
    description: "The type of encryption applied to the object (Google-managed, Customer-managed, or Customer-supplied)."
  }

  dimension: object_retention_profile {
    label: "Object retention profile"
    type: string
    sql:
          CASE
            WHEN ${TABLE}.retentionExpirationTime > CURRENT_TIMESTAMP() THEN 'Active retention'
            WHEN ${TABLE}.retentionExpirationTime <= CURRENT_TIMESTAMP() THEN 'Retention expired'
            ELSE 'No retention'
          END ;;
    drill_fields: [bucket_name, storage_class, days_until_expiration]
    description: "The retention profile of the object based on its retention expiration time. Returns 'Active retention' if the expiration is in the future, 'Retention expired' if in the past, or 'No retention' if no retention policy is applied."
  }

  dimension: object_size_unit {
    hidden: yes
    label: "Object size unit"
    type: string
    sql:
      CASE
        WHEN ${TABLE}.size >= POW(1024, 5) THEN "PiB"
        WHEN ${TABLE}.size >= POW(1024, 4) THEN "TiB"
        WHEN ${TABLE}.size >= POW(1024, 3) THEN "GiB"
        WHEN ${TABLE}.size >= POW(1024, 2) THEN "MiB"
        WHEN ${TABLE}.size >= 1024 THEN "KiB"
        ELSE "B"
      END;;
    description: "The byte-based unit of measure for the object's storage size, such as B, KiB, MiB, etc."
  }

  dimension: object_status {
    label: "Object status"
    type: string
    sql:
      CASE
        WHEN ${deleted_time} IS NOT NULL AND ${soft_delete_time} IS NULL
          THEN 'Noncurrent'
        WHEN ${deleted_time} IS NOT NULL AND ${soft_delete_time} IS NOT NULL
          THEN 'Soft-deleted'
        ELSE
          'Live'
      END;;
    description: "The current operational status of the object is represented in this field. Possible values include 'Noncurrent' for objects in a versioned state, 'Soft-deleted' for objects under a Soft-Delete policy, and 'Live' for objects with no deletion history."
  }

  dimension: prefix {
    label: "Object prefix"
    type: string
    sql:
      COALESCE(
        {% if prefix_depth._parameter_value == "1" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){1})')
        {% elsif prefix_depth._parameter_value == "2" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){2})')
        {% elsif prefix_depth._parameter_value == "3" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){3})')
        {% elsif prefix_depth._parameter_value == "4" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){4})')
        {% elsif prefix_depth._parameter_value == "5" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){5})')
        {% elsif prefix_depth._parameter_value == "6" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){6})')
        {% elsif prefix_depth._parameter_value == "7" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){7})')
        {% elsif prefix_depth._parameter_value == "8" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){8})')
        {% elsif prefix_depth._parameter_value == "9" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){9})')
        {% elsif prefix_depth._parameter_value == "10" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){10})')
        {% elsif prefix_depth._parameter_value == "11" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){11})')
        {% elsif prefix_depth._parameter_value == "12" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){12})')
        {% elsif prefix_depth._parameter_value == "13" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){13})')
        {% elsif prefix_depth._parameter_value == "14" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){14})')
        {% elsif prefix_depth._parameter_value == "15" %}
          REGEXP_EXTRACT(${TABLE}.name, r'^((?:[^/]+/){15})')
        {% else %}
          REGEXP_EXTRACT(${TABLE}.name, r'^(.*\/)[^\/]+$')
        {% endif %}
      , "-");;
    drill_fields: [object_name]
    link: {
      label: "Open Prefix in Google Cloud Console"
      url: "{% assign _proj_q = '' %}{% if project_attributes.project_id._is_selected %}{% if project_attributes.project_id._value != blank %}{% assign _proj_q = project_attributes.project_id._value | url_encode | prepend: '?project=' %}{% endif %}{% endif %}{% if bucket_name._is_selected %}{% if bucket_name._value != blank and value != '-' and value != blank %}https://console.cloud.google.com/storage/browser/{{ bucket_name._value | encode_uri }}/{{ value | encode_uri | replace: '%2F', '/' }}{{ _proj_q }}{% endif %}{% endif %}"
      icon_url: "https://www.gstatic.com/images/branding/product/1x/google_cloud_48dp.png"
    }
    description: "The Object Prefix dimension displays folder paths up to a specified depth, allowing users to analyze data at desired folder levels. For example, selecting a Prefix Depth of 'Second' shows paths like '/sub-folder1/sub-folder2/'."
  }

  dimension: soft_deleted_objects {
    label: "Is object Soft-deleted"
    hidden: no
    type: yesno
    sql: ${object_status} = 'Soft-deleted' ;;
    description: "A boolean flag denoting if the object is in a Soft-deleted state."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Aid Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Dimension Group -------------------------------
  # --------------------------------------------------------------------------------------------------------

  dimension_group: created {
    group_label: "Time created"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.timeCreated ;;
    description: "A timestamp representing the object's creation time"
  }

  dimension_group: custom {
    group_label: "Custom time"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.customTime ;;
    description: "This field allows users to set a custom timestamp for the object. Once assigned, this timestamp cannot be removed or modified to an earlier date and time."
  }

  dimension_group: deleted {
    group_label: "Time deleted"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.timeDeleted ;;
    description: "The timestamp when the object was deleted. Present for non-current or soft-deleted objects."
  }

  dimension_group: hard_delete {
    group_label: "Hard delete time"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.hardDeleteTime ;;
    description: "This field denotes the future timestamp at which the object's restorability will expire, calculated as the soft deletion timestamp plus the bucket's soft delete retention duration."
  }

  dimension_group: retention_expiration {
    group_label: "Retention expiration time"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.retentionExpirationTime ;;
    description: "The earliest permissible deletion time for this object, determined by applicable object and bucket retention policies."
  }

  dimension_group: snapshot {
    group_label: "Snapshot time"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.snapshotTime ;;
    description: "The snapshotTime field in the GCS Storage Intelligence table is a timestamp string in RFC 3339 format. It represents the point-in-time when the object snapshot was captured, effectively grouping object snapshots. For the precise time rows were inserted into the table, refer to the Events Explore."
  }

  dimension_group: soft_delete {
    group_label: "Soft delete time"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.softDeleteTime ;;
    description: "This field indicates the timestamp of the object's soft deletion."
  }

  dimension_group: storage_class_updated {
    group_label: "Time storage class updated"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.timeStorageClassUpdated ;;
    description: "The time of the object's Storage Class most recent update."
  }

  dimension_group: updated {
    group_label: "Updated"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.updated ;;
    description: "The time of the object's most recent update, shown in date/time format. This reflects all changes to the object's settings/metadata."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: average_storage_size {
    label: "Average storage size"
    type: average
    value_format: "#,##0.00"
    sql:
      {% if size_unit._parameter_value == "PiB" %}
        ${TABLE}.size / POW(1024,5)
      {% elsif size_unit._parameter_value == "TiB" %}
        ${TABLE}.size / POW(1024,4)
      {% elsif size_unit._parameter_value == "GiB" %}
        ${TABLE}.size / POW(1024,3)
      {% elsif size_unit._parameter_value == "MiB" %}
        ${TABLE}.size / POW(1024,2)
      {% elsif size_unit._parameter_value == "KiB" %}
        ${TABLE}.size / 1024
      {% else %}
        ${TABLE}.size
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = size_unit._parameter_value %}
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
    drill_fields: [project_attributes.project_id, bucket_name, location, storage_class, object_count, average_storage_size, total_storage_size]
    link: {
      label: "[Object Level] Top 100 Largest Individual Objects"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_top_objects_by_size._link | replace: '&limit=500', '' }}&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "A measure that displays the storage size average for all the objects, automatically using the best unit (KiB, MiB, etc.) in Looker. For CSV or Sheets downloads, select your preferred unit with the 'Size Unit' parameter."
  }

  measure: bucket_count {
    value_format_name: decimal_0
    label: "Total buckets"
    type: count_distinct
    sql: ${bucket_name} ;;
    description: "This measure calculates the count of unique buckets within the object's snapshot."
  }

  measure: object_count {
    label: "Total objects"
    value_format: "#,##0"
    type: count
    drill_fields: [summary_drill*]
    link: {
      label: "[Object Level] Top 100 Largest Individual Objects"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_top_objects_by_size._link | replace: '&limit=500', '' }}&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "[Object Level] Most Recently Created 100 Objects"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_top_objects_by_size._link | replace: '&limit=500', '' }}&sorts=object_attributes.created_date+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "[Bucket Level] Top 15 Buckets by Object Count (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_attributes.object_count\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_objects_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_attributes.object_count+desc&limit=15"
    }
    link: {
      label: "Object Count by Storage Class (Column Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_attributes.object_count\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_objects_by_storage_class._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_attributes.object_count+desc&limit=15"
    }
    link: {
      label: "Object Count by Size Tier: B/KiB/MiB/GiB (Column Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_attributes.object_count\":\"#AD7FE6\"},\"defaults_version\":1}' %}{{ drill_objects_by_size_unit._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_attributes.object_count+desc&limit=10"
    }
    description: "A measure that counts the total number of objects within a snapshot."
  }

  measure: selected_measure {
    hidden: yes
    label_from_parameter: aggregate_function
    type: number
    value_format: "#,##0.00"
    sql:
      {% if aggregate_function._parameter_value == "total_objects" %}
        ${object_count}
      {% elsif aggregate_function._parameter_value == "total_storage_size" %}
        ${total_storage_size}
      {% elsif aggregate_function._parameter_value == "average_storage_size" %}
        ${average_storage_size}
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_objects" %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign u = size_unit._parameter_value %}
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
      {% endif %}
    
      </a>
    ;;
    drill_fields: [summary_drill*]
    link: {
      label: "[Object Level] Top 100 Largest Individual Objects"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_top_objects_by_size._link | replace: '&limit=500', '' }}&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "[Bucket Level] Top 15 Buckets by Selected Metric (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_attributes.selected_measure\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_selected_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_attributes.selected_measure+desc&limit=15"
    }
    link: {
      label: "Selected Metric by Storage Class (Column Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_attributes.selected_measure\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_selected_by_storage_class._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_attributes.selected_measure+desc&limit=15"
    }
    description: "This measure allows users to select the displayed aggregation: Total Objects, Total Storage Size, or Average Object Size. The selected function is determined by the 'Aggregate Function' parameter."

  }

  measure: total_storage_size {
    label: "Total storage size"
    type: sum
    value_format: "#,##0.00"
    sql:
      {% if size_unit._parameter_value == "PiB" %}
        ${TABLE}.size / POW(1024,5)
      {% elsif size_unit._parameter_value == "TiB" %}
        ${TABLE}.size / POW(1024,4)
      {% elsif size_unit._parameter_value == "GiB" %}
        ${TABLE}.size / POW(1024,3)
      {% elsif size_unit._parameter_value == "MiB" %}
        ${TABLE}.size / POW(1024,2)
      {% elsif size_unit._parameter_value == "KiB" %}
        ${TABLE}.size / 1024
      {% else %}
        ${TABLE}.size
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if value == nil %}
        <span>-</span>
      {% else %}
        {% assign u = size_unit._parameter_value %}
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
    drill_fields: [summary_drill*]
    link: {
      label: "[Object Level] Top 100 Largest Individual Objects"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_top_objects_by_size._link | replace: '&limit=500', '' }}&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "[Object Level] Large Objects >= 1 GiB (Top 100)"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_top_objects_by_size._link | replace: '&limit=500', '' }}&f[object_attributes.object_size_unit]=GiB,TiB,PiB&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "[Bucket Level] Top 15 Buckets by Storage Size (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_attributes.total_storage_size\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_size_by_bucket._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_attributes.total_storage_size+desc&limit=15"
    }
    link: {
      label: "Storage Size by Storage Class (Column Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_attributes.total_storage_size\":\"#1A73E8\"},\"defaults_version\":1}' %}{{ drill_size_by_storage_class._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_attributes.total_storage_size+desc&limit=15"
    }
    link: {
      label: "Storage Size by Object Status: Live/Noncurrent/Soft-Deleted (Column)"
      url: "{% assign vis_config = '{\"type\":\"looker_column\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_attributes.total_storage_size\":\"#F9AB00\"},\"defaults_version\":1}' %}{{ drill_size_by_object_status._link | replace: '&limit=500', '' }}&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_attributes.total_storage_size+desc&limit=10"
    }
    description: "A measure that displays the storage size sum for all the objects, automatically using the best unit (KiB, MiB, etc.) in Looker. For CSV or Sheets downloads, select your preferred unit with the 'Size Unit' parameter."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Extra Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  measure: selected_cmek_metric {
    hidden: yes
    label: "{% if aggregate_function._parameter_value == 'total_objects' %}CMEK - Total objects{% elsif aggregate_function._parameter_value ==
    'total_storage_size' %}CMEK - Total storage size{% else %}CMEK Objects{% endif %}"
    type: number
    value_format: "#,##0.00"
    sql:
      {% if aggregate_function._parameter_value == "total_objects" %}
        ${total_cmek_objects}
      {% elsif aggregate_function._parameter_value == "total_storage_size" %}
        ${total_cmek_storage_size}
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_objects" %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign u = size_unit._parameter_value %}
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
      {% endif %}
    
      </a>
    ;;
    drill_fields: [project_attributes.project_id, bucket_name, object_encryption_type_formatted, selected_cmek_metric]
    link: {
      label: "[Object Level] Inspect Top 100 CMEK-Encrypted Objects"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_encryption_objects_detail._link | replace: '&limit=500', '' }}&f[object_attributes.encryption_type]=CMEK&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "Dynamically outputs either the total object count or total storage size for all objects encrypted with Customer-Managed Encryption Keys (CMEK), based on the selected aggregate_function parameter."
  }

  measure: selected_csek_metric {
    hidden: yes
    label: "{% if aggregate_function._parameter_value == 'total_objects' %}CSEK - Total objects{% elsif aggregate_function._parameter_value ==
    'total_storage_size' %}CSEK - Total storage size{% else %}CSEK Objects{% endif %}"
    type: number
    value_format: "#,##0.00"
    sql:
      {% if aggregate_function._parameter_value == "total_objects" %}
        ${total_csek_objects}
      {% elsif aggregate_function._parameter_value == "total_storage_size" %}
        ${total_csek_storage_size}
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_objects" %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign u = size_unit._parameter_value %}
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
      {% endif %}
    
      </a>
    ;;
    drill_fields: [project_attributes.project_id, bucket_name, object_encryption_type_formatted, selected_csek_metric]
    link: {
      label: "[Object Level] Inspect Top 100 CSEK-Encrypted Objects"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_encryption_objects_detail._link | replace: '&limit=500', '' }}&f[object_attributes.encryption_type]=CSEK&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "Dynamically outputs either the total object count or total storage size for all objects encrypted with Customer-Supplied Encryption Keys (CSEK), based on the selected aggregate_function parameter."
  }

  measure: selected_gmek_metric {
    hidden: yes
    label: "{% if aggregate_function._parameter_value == 'total_objects' %}GMEK - Total objects{% elsif aggregate_function._parameter_value ==
    'total_storage_size' %}GMEK - Total storage size{% else %}GMEK Objects{% endif %}"
    type: number
    value_format: "#,##0.00"
    sql:
      {% if aggregate_function._parameter_value == "total_objects" %}
        ${total_gmek_objects}
      {% elsif aggregate_function._parameter_value == "total_storage_size" %}
        ${total_gmek_storage_size}
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_objects" %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign u = size_unit._parameter_value %}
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
      {% endif %}
    
      </a>
    ;;
    drill_fields: [project_attributes.project_id, bucket_name, object_encryption_type_formatted, selected_gmek_metric]
    link: {
      label: "[Object Level] Inspect Top 100 GMEK-Encrypted Objects"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_encryption_objects_detail._link | replace: '&limit=500', '' }}&f[object_attributes.encryption_type]=GMEK&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "Dynamically outputs either the total object count or total storage size for all objects encrypted with Google-managed encryption keys (GMEK), based on the selected aggregate_function parameter."
  }

  measure: selected_no_retention_metric {
    hidden: yes
    label: "{% if aggregate_function._parameter_value == 'total_objects' %}No retention - Total objects{% elsif aggregate_function._parameter_value ==
    'total_storage_size' %}No retention - Total storage size{% else %}No retention{% endif %}"
    type: number
    value_format: "#,##0.00"
    sql:
      {% if aggregate_function._parameter_value == "total_objects" %}
        ${total_no_retention_objects}
      {% elsif aggregate_function._parameter_value == "total_storage_size" %}
        ${total_no_retention_storage_size}
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_objects" %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign u = size_unit._parameter_value %}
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
      {% endif %}
    
      </a>
    ;;
    drill_fields: [project_attributes.project_id, bucket_name, object_retention_profile, object_status, selected_no_retention_metric]
    link: {
      label: "[Object Level] Inspect Top 100 Objects Without Retention"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_retention_objects_detail._link | replace: '&limit=500', '' }}&f[object_attributes.object_retention_profile]=No%20retention&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "Dynamic measure for No Retention toggling between object count and storage size."
  }

  measure: selected_public_read_metric {
    hidden: yes
    label: "{% if aggregate_function._parameter_value == 'total_objects' %}Readable objects - Total objects{% elsif aggregate_function._parameter_value ==
    'total_storage_size' %}Readable objects - Total storage size{% else %}Readable objects{% endif %}"
    type: number
    value_format: "#,##0.00"
    sql:
      {% if aggregate_function._parameter_value == "total_objects" %}
        ${total_public_read_objects}
      {% elsif aggregate_function._parameter_value == "total_storage_size" %}
        ${total_public_read_storage_size}
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_objects" %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign u = size_unit._parameter_value %}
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
      {% endif %}
    
      </a>
    ;;
    drill_fields: [project_attributes.project_id, bucket_name, object_encryption_type_formatted, read_public_access, write_public_access, selected_public_read_metric]
    link: {
      label: "[Object Level] Inspect Top 100 Publicly Readable Objects"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_public_objects_detail._link | replace: '&limit=500', '' }}&f[object_attributes.read_public_access]=PUBLIC&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "[Bucket Level] Top 15 Buckets with Publicly Readable Objects (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_attributes.selected_public_read_metric\":\"#F9AB00\"},\"defaults_version\":1}' %}{{ drill_public_read_by_bucket._link | replace: '&limit=500', '' }}&f[object_attributes.read_public_access]=PUBLIC&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_attributes.selected_public_read_metric+desc&limit=15"
    }
    description: "Dynamic measure for Public Read Access toggling between object count and storage size."
  }

  measure: selected_public_write_metric {
    hidden: yes
    label: "{% if aggregate_function._parameter_value == 'total_objects' %}Writable objects - Total objects{% elsif
     aggregate_function._parameter_value == 'total_storage_size' %}Writable objects - Total storage size{% else %}Writable objects{% endif %}"
    type: number
    value_format: "#,##0.00"
    sql:
          {% if aggregate_function._parameter_value == "total_objects" %}
            ${total_public_write_objects}
          {% elsif aggregate_function._parameter_value == "total_storage_size" %}
            ${total_public_write_storage_size}
          {% endif %} ;;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_objects" %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign u = size_unit._parameter_value %}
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
      {% endif %}
    
      </a>
    ;;
    drill_fields: [project_attributes.project_id, bucket_name, object_encryption_type_formatted, read_public_access, write_public_access, selected_public_write_metric]
    link: {
      label: "[Object Level] Inspect Top 100 Publicly Writable Objects"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_public_objects_detail._link | replace: '&limit=500', '' }}&f[object_attributes.write_public_access]=PUBLIC&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    link: {
      label: "[Bucket Level] Top 15 Buckets with Publicly Writable Objects (Bar Chart)"
      url: "{% assign vis_config = '{\"type\":\"looker_bar\",\"x_axis_gridlines\":false,\"y_axis_gridlines\":true,\"show_view_names\":false,\"show_value_labels\":true,\"legend_position\":\"center\",\"series_colors\":{\"object_attributes.selected_public_write_metric\":\"#EA4335\"},\"defaults_version\":1}' %}{{ drill_public_write_by_bucket._link | replace: '&limit=500', '' }}&f[object_attributes.write_public_access]=PUBLIC&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis&sorts=object_attributes.selected_public_write_metric+desc&limit=15"
    }
    description: "Dynamic measure for Public Write Access toggling between object count and storage size."
  }

  measure: selected_retention_active_metric {
    hidden: yes
    label: "{% if aggregate_function._parameter_value == 'total_objects' %}Active retention - Total objects{% elsif aggregate_function._parameter_value ==
    'total_storage_size' %}Active retention - Total storage size{% else %}Active retention{% endif %}"
    type: number
    value_format: "#,##0.00"
    sql:
      {% if aggregate_function._parameter_value == "total_objects" %}
        ${total_retention_active_objects}
      {% elsif aggregate_function._parameter_value == "total_storage_size" %}
        ${total_retention_active_storage_size}
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_objects" %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign u = size_unit._parameter_value %}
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
      {% endif %}
    
      </a>
    ;;
    drill_fields: [project_attributes.project_id, bucket_name, object_retention_profile, retain_until_time_lock_status, selected_retention_active_metric]
    link: {
      label: "[Object Level] Inspect Top 100 Active-Retention Objects"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_retention_objects_detail._link | replace: '&limit=500', '' }}&f[object_attributes.object_retention_profile]=Active%20retention&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "A dynamic measure that displays either the total number of objects or the total storage size for objects with an active retention period, depending on the selected aggregate function."
  }

  measure: selected_retention_expired_metric {
    hidden: yes
    label: "{% if aggregate_function._parameter_value == 'total_objects' %}Retention expired - Total objects{% elsif aggregate_function._parameter_value ==
    'total_storage_size' %}Retention expired - Total storage size{% else %}Retention expired{% endif %}"
    type: number
    value_format: "#,##0.00"
    sql:
      {% if aggregate_function._parameter_value == "total_objects" %}
        ${total_retention_expired_objects}
      {% elsif aggregate_function._parameter_value == "total_storage_size" %}
        ${total_retention_expired_storage_size}
      {% endif %};;
    html:
      <a href="#drillmenu" target="_self" style="color:inherit;text-decoration:none;">
      {% if aggregate_function._parameter_value == "total_objects" %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign n_int = value | round: 0 | append: '' | split: '.' | first %}
          {% assign digits = n_int | split: '' %}
          {% assign nlen = digits.size %}
          <span>{% for d in digits %}{% assign rem = nlen | minus: forloop.index | modulo: 3 %}{{ d }}{% if rem == 0 and forloop.last == false and d != '-' %},{% endif %}{% endfor %}</span>
        {% endif %}
      {% else %}
        {% if value == nil %}
          <span>-</span>
        {% else %}
          {% assign u = size_unit._parameter_value %}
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
      {% endif %}
    
      </a>
    ;;
    drill_fields: [project_attributes.project_id, bucket_name, object_retention_profile, retain_until_time_lock_status, selected_retention_expired_metric]
    link: {
      label: "[Object Level] Inspect Top 100 Retention-Expired Objects"
      url: "{% assign vis_config = '{\"type\":\"looker_grid\",\"show_view_names\":false,\"show_row_numbers\":true,\"size_to_fit\":true,\"truncate_text\":false,\"table_theme\":\"white\",\"defaults_version\":1}' %}{{ drill_retention_objects_detail._link | replace: '&limit=500', '' }}&f[object_attributes.object_retention_profile]=Retention%20expired&sorts=object_attributes.size+desc&limit=100&vis_config={{ vis_config | url_encode }}&toggle=dat,pik,vis"
    }
    description: "A dynamic measure that displays either the total number of objects or the total storage size for objects whose retention expiration time has passed, depending on the selected aggregate function."
  }

  measure: total_cmek_objects {
    label: "Total CMEK objects"
    type: count
    hidden: yes
    filters: [encryption_type: "CMEK"]
    description: "The total number of objects encrypted using Customer-Managed Encryption Keys (CMEK)."
  }

  measure: total_cmek_storage_size {
    label: "Total storage size - CMEK objects"
    type: sum
    hidden: yes
    value_format: "#,##0.00"
    filters: [encryption_type: "CMEK"]
    sql:
          {% if size_unit._parameter_value == "PiB" %}
            ${TABLE}.size / POW(1024, 5)
          {% elsif size_unit._parameter_value == "TiB" %}
            ${TABLE}.size / POW(1024, 4)
          {% elsif size_unit._parameter_value == "GiB" %}
            ${TABLE}.size / POW(1024, 3)
          {% elsif size_unit._parameter_value == "MiB" %}
            ${TABLE}.size / POW(1024, 2)
          {% elsif size_unit._parameter_value == "KiB" %}
            ${TABLE}.size / 1024
          {% else %}
            ${TABLE}.size
          {% endif %} ;;
    description: "The total storage size of all objects encrypted using Customer-Managed Encryption Keys (CMEK), dynamically formatted by the selected size unit."
  }

  measure: total_csek_objects {
    label: "Total CSEK objects"
    type: count
    hidden: yes
    filters: [encryption_type: "CSEK"]
    description: "The total number of objects encrypted using Customer-Supplied Encryption Keys (CSEK)."
  }

  measure: total_csek_storage_size {
    label: "Total storage size - CSEK objects"
    type: sum
    hidden: yes
    value_format: "#,##0.00"
    filters: [encryption_type: "CSEK"]
    sql:
          {% if size_unit._parameter_value == "PiB" %}
            ${TABLE}.size / POW(1024, 5)
          {% elsif size_unit._parameter_value == "TiB" %}
            ${TABLE}.size / POW(1024, 4)
          {% elsif size_unit._parameter_value == "GiB" %}
            ${TABLE}.size / POW(1024, 3)
          {% elsif size_unit._parameter_value == "MiB" %}
            ${TABLE}.size / POW(1024, 2)
          {% elsif size_unit._parameter_value == "KiB" %}
            ${TABLE}.size / 1024
          {% else %}
            ${TABLE}.size
          {% endif %} ;;
    description: "The total storage size of all objects encrypted using Customer-Supplied Encryption Keys (CSEK), dynamically formatted by the selected size unit."
  }

  measure: total_gmek_objects {
    label: "Total GMEK objects"
    type: count
    hidden: yes
    filters: [encryption_type: "GMEK"]
    description: "The total number of objects encrypted using Google-owned and Google-managed encryption keys (GMEK)."
  }

  measure: total_gmek_storage_size {
    label: "Total storage size - GMEK objects"
    type: sum
    hidden: yes
    value_format: "#,##0.00"
    filters: [encryption_type: "GMEK"]
    sql:
          {% if size_unit._parameter_value == "PiB" %}
            ${TABLE}.size / POW(1024, 5)
          {% elsif size_unit._parameter_value == "TiB" %}
            ${TABLE}.size / POW(1024, 4)
          {% elsif size_unit._parameter_value == "GiB" %}
            ${TABLE}.size / POW(1024, 3)
          {% elsif size_unit._parameter_value == "MiB" %}
            ${TABLE}.size / POW(1024, 2)
          {% elsif size_unit._parameter_value == "KiB" %}
            ${TABLE}.size / 1024
          {% else %}
            ${TABLE}.size
          {% endif %} ;;
    description: "The total storage size of all objects encrypted using Google-owned and Google-managed encryption keys (GMEK), dynamically formatted by the selected size unit."
  }

  measure: total_no_retention_objects {
    label: "Total objects without retention"
    type: count
    hidden: yes
    filters: [has_no_retention: "yes"]
    description: "The total number of objects that have no retention expiration time."
  }

  measure: total_no_retention_storage_size {
    label: "Total storage size - inactive retention objects"
    type: number
    hidden: yes
    value_format: "#,##0.00"
    sql:
          {% if size_unit._parameter_value == "PiB" %}
            ${total_no_retention_storage_size_bytes} / POW(1024, 5)
          {% elsif size_unit._parameter_value == "TiB" %}
            ${total_no_retention_storage_size_bytes} / POW(1024, 4)
          {% elsif size_unit._parameter_value == "GiB" %}
            ${total_no_retention_storage_size_bytes} / POW(1024, 3)
          {% elsif size_unit._parameter_value == "MiB" %}
            ${total_no_retention_storage_size_bytes} / POW(1024, 2)
          {% elsif size_unit._parameter_value == "KiB" %}
            ${total_no_retention_storage_size_bytes} / 1024
          {% else %}
            ${total_no_retention_storage_size_bytes}
          {% endif %} ;;
    description: "The total storage size of objects with no retention policy, dynamically converted to the selected size unit."
  }

  measure: total_no_retention_storage_size_bytes {
    label: "Total storage size - inactive retention objects (bytes)"
    type: sum
    hidden: yes
    sql: ${TABLE}.size ;;
    filters: [has_no_retention: "yes"]
    description: "The raw total storage size (in bytes) of objects that have no active retention policy."
  }

  measure: total_public_read_objects {
    label: "Total public read objects"
    type: count
    hidden: yes
    filters: [read_public_access: "PUBLIC"]
    description: "The total number of objects with Public read access."
  }

  measure: total_public_read_storage_size {
    label: "Total storage size - public read objects"
    type: sum
    hidden: yes
    value_format: "#,##0.00"
    sql:
      CASE WHEN ${read_public_access} = 'PUBLIC' THEN
        {% if size_unit._parameter_value == "PiB" %}
          ${TABLE}.size / POW(1024, 5)
        {% elsif size_unit._parameter_value == "TiB" %}
          ${TABLE}.size / POW(1024, 4)
        {% elsif size_unit._parameter_value == "GiB" %}
          ${TABLE}.size / POW(1024, 3)
        {% elsif size_unit._parameter_value == "MiB" %}
          ${TABLE}.size / POW(1024, 2)
        {% elsif size_unit._parameter_value == "KiB" %}
          ${TABLE}.size / 1024
        {% else %}
          ${TABLE}.size
        {% endif %}
      ELSE 0 END ;;
    description: "The total storage size of objects with Public read access."
  }

  measure: total_public_write_objects {
    label: "Total public write objects"
    type: count
    hidden: yes
    filters: [write_public_access: "PUBLIC"]
    description: "The total number of objects with Public Write access."
  }

  measure: total_public_write_storage_size {
    label: "Total public write storage size"
    type: sum
    hidden: yes
    value_format: "#,##0.00"
    sql:
          CASE WHEN ${write_public_access} = 'PUBLIC' THEN
            {% if size_unit._parameter_value == "PiB" %}
              ${TABLE}.size / POW(1024, 5)
            {% elsif size_unit._parameter_value == "TiB" %}
              ${TABLE}.size / POW(1024, 4)
            {% elsif size_unit._parameter_value == "GiB" %}
              ${TABLE}.size / POW(1024, 3)
            {% elsif size_unit._parameter_value == "MiB" %}
              ${TABLE}.size / POW(1024, 2)
            {% elsif size_unit._parameter_value == "KiB" %}
              ${TABLE}.size / 1024
            {% else %}
              ${TABLE}.size
            {% endif %}
          ELSE 0 END ;;
    description: "The total storage size of objects with Public write access."
  }

  measure: total_retention_active_objects {
    label: "Total active retention objects"
    type: count
    hidden: yes
    filters: [is_retention_active: "yes"]
    description: "The total number of objects whose retention expiration time has not yet passed."
  }

  measure: total_retention_active_storage_size {
    label: "Total storage size - active retention objects"
    type: number
    hidden: yes
    value_format: "#,##0.00"
    sql:
      {% if size_unit._parameter_value == "PiB" %}
        ${total_retention_active_storage_size_bytes} / POW(1024, 5)
      {% elsif size_unit._parameter_value == "TiB" %}
        ${total_retention_active_storage_size_bytes} / POW(1024, 4)
      {% elsif size_unit._parameter_value == "GiB" %}
        ${total_retention_active_storage_size_bytes} / POW(1024, 3)
      {% elsif size_unit._parameter_value == "MiB" %}
        ${total_retention_active_storage_size_bytes} / POW(1024, 2)
      {% elsif size_unit._parameter_value == "KiB" %}
        ${total_retention_active_storage_size_bytes} / 1024
      {% else %}
        ${total_retention_active_storage_size_bytes}
      {% endif %} ;;
    description: "The total storage size of Retention Active objects, dynamically converted to the selected size unit."
  }

  measure: total_retention_active_storage_size_bytes {
    label: "Total storage size - active retention objects (bytes)"
    type: sum
    hidden: yes
    sql: ${TABLE}.size ;;
    filters: [is_retention_active: "yes"]
    description: "The raw total storage size (in bytes) of objects whose retention is active."
  }

  measure: total_retention_expired_objects {
    label: "Total retention-expired objects"
    type: count
    hidden: yes
    filters: [is_retention_expired: "yes"]
    description: "The total number of objects whose retention expiration time has passed."
  }

  measure: total_retention_expired_storage_size {
    label: "Total storage size - expired retention objects"
    type: number
    hidden: yes
    value_format: "#,##0.00"
    sql:
          {% if size_unit._parameter_value == "PiB" %}
            ${total_retention_expired_storage_size_bytes} / POW(1024, 5)
          {% elsif size_unit._parameter_value == "TiB" %}
            ${total_retention_expired_storage_size_bytes} / POW(1024, 4)
          {% elsif size_unit._parameter_value == "GiB" %}
            ${total_retention_expired_storage_size_bytes} / POW(1024, 3)
          {% elsif size_unit._parameter_value == "MiB" %}
            ${total_retention_expired_storage_size_bytes} / POW(1024, 2)
          {% elsif size_unit._parameter_value == "KiB" %}
            ${total_retention_expired_storage_size_bytes} / 1024
          {% else %}
            ${total_retention_expired_storage_size_bytes}
          {% endif %} ;;
    description: "The total storage size of objects whose retention expiration time has passed, dynamically converted to the
    selected size unit."
  }

  measure: total_retention_expired_storage_size_bytes {
    label: "Total storage size - expired retention objects (bytes)"
    type: sum
    hidden: yes
    sql: ${TABLE}.size ;;
    filters: [is_retention_expired: "yes"]
    description: "The raw total storage size (in bytes) of objects whose retention expiration time has passed."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Aid Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Parameters - Dimensions -------------------------------
  # --------------------------------------------------------------------------------------------------------

  parameter: prefix_depth {
    label: "Prefix depth"
    type: unquoted
    allowed_value: {
      label: "1"
      value: "1"
    }

    allowed_value: {
      label: "2"
      value: "2"
    }

    allowed_value: {
      label: "3"
      value: "3"
    }

    allowed_value: {
      label: "4"
      value: "4"
    }

    allowed_value: {
      label: "5"
      value: "5"
    }

    allowed_value: {
      label: "6"
      value: "6"
    }

    allowed_value: {
      label: "7"
      value: "7"
    }

    allowed_value: {
      label: "8"
      value: "8"
    }

    allowed_value: {
      label: "9"
      value: "9"
    }

    allowed_value: {
      label: "10"
      value: "10"
    }

    allowed_value: {
      label: "11"
      value: "11"
    }

    allowed_value: {
      label: "12"
      value: "12"
    }

    allowed_value: {
      label: "13"
      value: "13"
    }

    allowed_value: {
      label: "14"
      value: "14"
    }

    allowed_value: {
      label: "15"
      value: "15"
    }

    allowed_value: {
      label: "Full prefix"
      value: "full_prefix"
    }

    default_value: "full_prefix"
    description: "This parameter allows users to specify the prefix depth for the prefix dimension. The default value, 'Full Prefix', displays the complete prefix for objects within a directory hierarchy."
  }

  parameter: size_unit {
    type: unquoted
    label: "Storage size unit"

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
    description: "This parameter allows users to select the desired byte unit for storage size visualizations and file downloads (CSV, Sheets). The default value is GiB."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Parameter - Measures -------------------------------
  # --------------------------------------------------------------------------------------------------------

  parameter: aggregate_function {
    hidden: yes
    label: "Selected measure"
    type: unquoted
    allowed_value: {
      label: "Total Objects"
      value: "total_objects"
    }

    allowed_value: {
      label: "Total Storage Size"
      value: "total_storage_size"
    }

    default_value: "total_objects"
    description: "This parameter allows users to specify the aggregated function for the 'Selected Measure' field. The default measure for this parameter is Total Objects."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Drill Helper Measures ----------------------
  # --------------------------------------------------------------------------------------------------------

  measure: drill_encryption_objects_detail {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [project_attributes.project_id, bucket_name, object_name, storage_class, object_encryption_type_formatted, size, created_date]
    description: "Object-level drill helper listing individual encrypted objects (CMEK, CSEK, or GMEK)."
  }

  measure: drill_objects_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, object_count]
    description: "Drill helper for Top-N buckets by object count (1 dim + 1 measure)."
  }

  measure: drill_objects_by_size_unit {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [object_size_unit, object_count]
    description: "Drill helper for object count by size tier (B/KiB/MiB/GiB/TiB) to expose small-file overhead."
  }

  measure: drill_objects_by_storage_class {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [storage_class, object_count]
    description: "Drill helper for object count by storage class (1 dim + 1 measure)."
  }

  measure: drill_public_objects_detail {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [project_attributes.project_id, bucket_name, object_name, read_public_access, write_public_access, object_encryption_type_formatted, size]
    description: "Object-level security alert drill helper listing individual publicly readable or writable objects."
  }

  measure: drill_public_read_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, selected_public_read_metric]
    description: "Drill helper for Top-N buckets containing publicly readable objects (1 dim + 1 filtered measure)."
  }

  measure: drill_public_write_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, selected_public_write_metric]
    description: "Drill helper for Top-N buckets containing publicly writable objects (1 dim + 1 filtered measure)."
  }

  measure: drill_retention_objects_detail {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [project_attributes.project_id, bucket_name, object_name, object_retention_profile, retain_until_time_lock_status, days_until_expiration, size]
    description: "Object-level retention compliance drill helper listing individual objects by retention status."
  }

  measure: drill_selected_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, selected_measure]
    description: "Parameter-aware drill helper for Top-N buckets by selected object metric."
  }

  measure: drill_selected_by_storage_class {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [storage_class, selected_measure]
    description: "Parameter-aware drill helper for selected object metric by storage class."
  }

  measure: drill_size_by_bucket {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [bucket_name, total_storage_size]
    description: "Drill helper for Top-N buckets by object storage size (1 dim + 1 measure)."
  }

  measure: drill_size_by_object_status {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [object_status, total_storage_size]
    description: "Drill helper for storage size by object status (Live vs Noncurrent vs Soft-Deleted)."
  }

  measure: drill_size_by_storage_class {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [storage_class, total_storage_size]
    description: "Drill helper for object storage size by storage class (1 dim + 1 measure)."
  }

  measure: drill_top_objects_by_size {
    hidden: yes
    type: number
    sql: 1 ;;
    drill_fields: [top_objects_detail*]
    description: "Cost-safe drill helper for Top 100 largest individual objects."
  }

  # --------------------------------------------------------------------------------------------------------
  # ---------------------------- Sets (Drill Fields) ------------------------
  # --------------------------------------------------------------------------------------------------------

  set: retention_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      object_retention_profile,
      retain_until_time_lock_status,
      object_count,
      total_storage_size
    ]
  }

  set: security_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      object_encryption_type_formatted,
      read_public_access,
      write_public_access,
      object_count,
      total_storage_size
    ]
  }

  set: summary_drill {
    fields: [
      project_attributes.project_id,
      bucket_name,
      location,
      storage_class,
      object_count,
      total_storage_size
    ]
  }

  set: top_objects_detail {
    fields: [
      bucket_name,
      object_name,
      storage_class,
      object_status,
      content_type,
      size,
      created_date
    ]
  }

  drill_fields: [summary_drill*]
}
