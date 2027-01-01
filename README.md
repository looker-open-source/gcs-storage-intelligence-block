# Google Cloud Storage — Storage Intelligence Looker Block (v3.0.0)

> This is not an officially supported Google product. This project is not eligible for the [Google Open Source Software Vulnerability Rewards Program](https://bughunters.google.com/open-source-security).

This Looker Block integrates directly with your **Google Cloud Storage Intelligence** BigQuery linked dataset to deliver executive and operational analytics across storage footprint, cost optimization, security &amp; compliance, object context governance, regional egress, API latency, and ingestion health.

- **Zero Persistent Derived Tables (PDTs) Required:** All derived tables in `v3.0.0` are ephemeral SQL derived tables/CTEs—no BigQuery scratch dataset, no write permissions, and no PDT service account are needed.
- **BigQuery Cost Notice:** Storage Intelligence datasets can be large at enterprise scale. Review the [BigQuery Cost Control &amp; 90-Day Retention](#4-architecture-caching--bigquery-cost-control) guidance before broad rollout.
- **Exclusive Compatibility:** Designed exclusively for Google Cloud Storage Intelligence BigQuery linked datasets. Pointing this block at other schemas or databases will produce query errors.
- **Support &amp; Feedback:** Reach out to **insights-customer-support@google.com**.

---

## Table of Contents

1. [Prerequisites &amp; Minimal GCP / BigQuery IAM Permissions](#1-prerequisites--minimal-gcp--bigquery-iam-permissions)
2. [Quick Start &amp; Installation](#2-quick-start--installation)
3. [Dashboards, Explores &amp; Interactive Features (v3.0.0)](#3-dashboards-explores--interactive-features-v300)
4. [Architecture, Caching &amp; BigQuery Cost Control](#4-architecture-caching--bigquery-cost-control)
5. [Customizing Without Breaking Upgrades](#5-customizing-without-breaking-upgrades)
6. [Troubleshooting &amp; FAQ](#6-troubleshooting--faq)
7. [BigQuery Schema Reference (12 Views + Regions CTE)](#7-bigquery-schema-reference-12-views--regions-cte)
8. [v3.0.0 Highlights &amp; Support](#8-v300-highlights--support)

---

## 1. Prerequisites &amp; Minimal GCP / BigQuery IAM Permissions

### 1.1 Enable Storage Intelligence
1. Review the [Cloud Storage Intelligence overview](https://cloud.google.com/storage/docs/storage-intelligence/overview).
2. Activate and configure your linked dataset in BigQuery following [Configure and manage Storage Intelligence](https://cloud.google.com/storage/docs/storage-intelligence/configure-and-manage-storage-intelligence).
3. **Zero Workload Impact:** Enabling Storage Intelligence has no operational impact on GCS serving workloads; it only grants read metadata/activity permissions to the Storage Intelligence service agent.
4. **Data Sovereignty:** Linked datasets can consolidate data across multiple GCP regions. If you have regional sovereignty requirements, configure one linked dataset per sovereign region.

### 1.2 Least-Privilege BigQuery IAM Roles for Looker

Because this block uses **zero Persistent Derived Tables (PDTs)**, your Looker BigQuery connection only requires read and query-job permissions:

| Principal | Required IAM Role | Scope | Why It Is Needed |
| :--- | :--- | :--- | :--- |
| Looker Service Account (or OAuth Users) | `roles/bigquery.dataViewer` | Storage Intelligence linked dataset | Read-only access to the 12 Storage Intelligence BigQuery views. |
| Looker Service Account (or OAuth Users) | `roles/bigquery.jobUser` | BigQuery billing / query-execution project | Submit read-only BigQuery queries from Looker dashboards and Explores. |
| **Not Required** | ~~`roles/bigquery.dataEditor` / PDT Temp Dataset~~ | N/A | **No PDTs are used** in `v3.0.0`; you do **not** need to enable PDTs or create a temporary scratch dataset on your Looker connection. |

---

## 2. Quick Start &amp; Installation

### Step 1 — Create &amp; Test Your BigQuery Connection in Looker
1. Choose your BigQuery authentication method in Google Cloud:
   - **Service Account** (recommended for shared dashboards): [Authentication with BigQuery service accounts](https://cloud.google.com/looker/docs/db-config-google-bigquery#bigquery_service_accounts)
   - **OAuth** (per-user BigQuery credentials): [Authentication with OAuth](https://cloud.google.com/looker/docs/db-config-google-bigquery#oauth_for_bigquery_connections)
2. Configure the BigQuery connection in Looker (**Admin &gt; Connections &gt; Add Connection**): see [Connecting Looker to BigQuery](https://cloud.google.com/looker/docs/db-config-google-bigquery#connecting_looker_to_bigquery). *(Leave **Persistent Derived Tables** unchecked unless required by other projects sharing this connection.)*
3. Click **Test** to verify connectivity and query execution: see [Testing the connection](https://cloud.google.com/looker/docs/db-config-google-bigquery#testing_the_connection).

### Step 2 — Install the Block

#### Option A: Looker Marketplace (Recommended)
1. Open your Looker instance and click the **Marketplace** icon in the top-right navigation bar.
2. Search for **Google Cloud Storage - Storage Intelligence** and click **Install**.
3. When prompted for block constants, enter your Looker **Connection Name**, GCP **Project ID**, and Storage Intelligence **BigQuery Linked Dataset Name**.

#### Option B: Customer-Hosted / Manual Git Installation
1. Clone or download this repository as a ZIP archive from GitHub and mirror it into your enterprise Git repository.
2. In Looker, switch to **Development Mode** ([instructions](https://cloud.google.com/looker/docs/dev-mode-prod-mode#switching_in_and_out_of_development_mode)).
3. Navigate to **Develop &gt; Projects &gt; New LookML Project**, name it `gcs_storage_intelligence_block` (or your preferred name), choose **Create Blank Project**, and connect your Git repository (or upload the project files).
4. Update the three constants in `manifest.lkml` with your environment values:
   ```lookml
   constant: CONNECTION_NAME {
     value: "your_connection_name"
     export: override_required
   }
   constant: PROJECT_ID {
     value: "your_project_id"
     export: override_required
   }
   constant: BIGQUERY_DATASET {
     value: "your_bigquery_dataset"
     export: override_required
   }
   ```
5. *(Bundled Lightweight GeoJSON — Air-Gapped Ready)* The regional map layer in `attributes/map_layers/gcs_regions.lkml` loads directly from the bundled ultra-lightweight dissolved `maps/regions.geojson` (~37 KB, ~13 KB gzipped) via `file: "/maps/regions.geojson"`, working out of the box even in air-gapped Looker instances without external GitHub egress. Country and point maps use Looker's native `countries` layer and lat/lon `coordinates` from `regions_information.view.lkml`.
   ```lookml
   map_layer: gcs_regions {
     file: "/maps/regions.geojson"
     # url: "https://raw.githubusercontent.com/looker-open-source/gcs-storage-intelligence-block/master/maps/regions.geojson"
     property_key: "Region"
   }
   ```
6. Validate LookML and deploy to production. Open the dashboards from **Folders &gt; LookML Dashboards** (starting with **GCS Storage Intelligence - General Analysis**).

### Step 3 — Install the Sankey Visualization (Required for 2 Dashboards)
The **Bucket Region Activity** and **Context Catalog** dashboards use the **Sankey Diagram Visualization** to render cross-region traffic flows and context key-to-value relationships.

- **Via Looker Marketplace:** Click the **Marketplace** icon &rarr; **Discover** &rarr; search for **Sankey Visualization** &rarr; click **Install**.
- **Manual Fallback (No Marketplace Access):** Download [looker-open-source/viz-sankey-marketplace](https://github.com/looker-open-source/viz-sankey-marketplace), deploy it to a Looker project, and note that both Sankey dashboard tiles expect the standard Marketplace visualization ID `marketplace_viz_sankey::sankey-marketplace`; if your manual project registers a different project prefix (for example, `viz-sankey-marketplace::sankey-marketplace`), update the two `type:` entries in `dashboards/bucket_region_activity.dashboard.lookml` and `dashboards/context_catalog.dashboard.lookml` to match.

---

## 3. Dashboards, Explores &amp; Interactive Features (v3.0.0)

### 3.1 Nine Pre-Built Operational Dashboards

| Dashboard | Primary Audience | What It Covers |
| :--- | :--- | :--- |
| **General Analysis** | Executive / Platform | Storage footprint overview, total buckets &amp; objects, storage class mix, regional map, top buckets/objects, and direct link to Dataset Status. |
| **Cost Management** | FinOps | Storage class distribution, unoptimized buckets lacking Lifecycle rules or Autoclass, aging Standard objects, soft-deleted storage, and archival savings opportunities. |
| **Security &amp; Compliance** | SecOps / GRC | Public Access Prevention (`enforced` vs. `inherited`), Uniform Bucket-Level Access (UBLA), public-read/write object exposure, encryption posture (`GMEK`/`CMEK`/`CSEK`), and retention locks. |
| **Context Catalog** | Data Governance / AI | Object context coverage across buckets, top context keys &amp; values (Sankey flow), extended JSON payload adoption, and prefix-level metadata annotations. |
| **Bucket Activity** | SRE / FinOps | Bucket-level requests, ingress/egress throughput, HTTP 2xx/4xx/5xx &amp; 429 throttling trends, and top hotspot prefixes. |
| **Project Activity** | Platform / FinOps | Project-level comparison of total requests, ingress/egress bandwidth, operation types (read/write/list/update/delete), and HTTP response code breakdown. |
| **Object Events** | SRE / Performance | Granular object API logs, **P95 and average request latency (ms)**, HTTP method distribution (`PUT`/`POST`/`PATCH`/`DELETE`), and 429 error reasons. |
| **Bucket Region Activity** | FinOps / Network | Cross-region vs. same-region data transfers, interactive Sankey flow corridors, and bucket-level regional traffic share (`traffic_percentage`). |
| **Dataset Status (Errors &amp; Events)** | Platform Ops | Daily global &amp; regional snapshot refresh monitoring (`eventCode 1/2/3`), activity journal cadence, and actionable troubleshooting for configuration/IAM errors (`errorCode 1–6`). |

### 3.2 Key Interactive Capabilities in `v3.0.0`

- **Filter-Preserving Cross-Dashboard Navigation:** Every dashboard features a unified 2-row Google Material navigation header, bottom **Previous / Next** buttons, and the **Storage Intelligence - Dataset status** banner on *General Analysis*. Clicking any destination preserves applicable filters (`Project`, `Bucket`, `Location`, `Date range`, `Storage class`, `Size unit`) in the same tab, automatically translates `Project name` &harr; `Project ID` when moving to/from *Context Catalog*, and safely strips synthetic `Global` event locations when leaving *Dataset Status*.
- **337 Contextual Drill-Downs, Cross-Explore Links &amp; Direct GCS Console Links:** Left-click KPI scorecards, chart bars, or bucket/object names to inspect underlying objects, daily time-series trends, error breakdowns, or open the exact bucket/object directly in Google Cloud Console (230 helper-backed drill links, 87 cross-Explore URLs, and 20 Cloud Console URLs across 80 reusable drill sets).
- **Period-over-Period Analysis (`analysis_date_filter`):** Four Explores (`bucket_activity`, `project_activity`, `object_events`, `bucket_region_activity`) include a dedicated **Period-over-Period** field group:
  1. Add **Period-over-Period &gt; Snapshot start range** (`analysis_date_filter`) as a filter (e.g., `14 days` or `7 days`).
  2. Select any `*_current`, `*_previous`, and `*_pop_change` measures.
  3. Looker automatically compares the active window against the immediately preceding window of equal duration.
- **Curated Explore Sidebar &amp; 34 Built-in Quick Starts:** All 10 business Explores are grouped cleanly under **GCS Storage Intelligence** in the Looker Explore menu, auxiliary plumbing views (`regions_information`, `bucket_totals_summary`, `status_values`, `client_error_status`, `dashboard_navigation`, and drill helper tables) are cleanly hidden (`hidden: yes`), and each Explore includes **2–5 persona-tagged Quick Start queries** (`FinOps`, `SecOps`, `SRE`, `Data Governance`, `Platform Ops`) that work both as 1-click Explore starters and as golden queries for **Gemini in Looker / Conversational Analytics**.

### 3.3 Ten Business Explores (Grouped Under `GCS Storage Intelligence`)

| Explore Label | LookML Name | Quick Starts | Primary Use Case |
| :--- | :--- | :---: | :--- |
| **Bucket Attributes (Latest Snapshot)** | `bucket_attributes` | 5 | Latest bucket inventory, FinOps optimization, IAM/encryption posture, and object context coverage. |
| **Object Attributes (Latest Snapshot)** | `object_attributes` | 5 | Object-level inventory, public-read triage, soft-deleted objects, aging storage, and file extensions. |
| **Bucket Activity** | `bucket_activity` | 4 | Bucket throughput, HTTP response codes, 429 prefix hotspots, and Period-over-Period egress surge. |
| **Object Events** | `object_events` | 4 | Object-level API events, P95 &amp; average latency, 429 error reasons, mutations, and PoP latency regressions. |
| **Bucket Region Activity** | `bucket_region_activity` | 3 | Cross-region egress corridors, same-region vs. cross-region splits, and PoP egress shifts. |
| **Project Activity** | `project_activity` | 3 | Project-level request volume, ingress/egress bandwidth, error trends, and PoP project deltas. |
| **Object Contexts Catalog** | `object_contexts_catalog` | 3 | Context key-value distributions, annotated bucket rankings, and extended JSON payload discovery. |
| **Bucket Attributes History** | `bucket_attributes_history` | 3 | Longitudinal daily storage growth by total footprint, storage class, and GCP project. |
| **Dataset Ingestion Events** | `events` | 2 | Global (`eventCode 2`) and regional (`eventCode 1`/`3`) snapshot refresh freshness tracking. |
| **Dataset Configuration Errors** | `error_attributes` | 2 | Active configuration/IAM failures (`errorCode 1–6`) with bucket names and remediation steps. |

---

## 4. Architecture, Caching &amp; BigQuery Cost Control

### 4.1 Serverless Pipeline &amp; Data Freshness
- **Data Generation:** Google Cloud Storage Intelligence systematically inventories your storage buckets, objects, contexts, and API activity logs.
- **Zero-ETL BigQuery Linked Dataset:** Data is exposed automatically as 12 read-only views inside your BigQuery linked dataset—no custom ETL pipelines or scheduled copies are required.
- **In-Place Looker Modeling (`0` PDTs):** Looker queries BigQuery directly using two datagroup caching policies defined in `attributes/datagroups/`:
  - `storage_intelligence_metadata_datagroup` (`attributes/datagroups/metadata_datagroup.lkml`, for daily metadata &amp; context views)
  - `storage_intelligence_activity_datagroup` (`attributes/datagroups/activity_datagroup.lkml`, for continuous activity &amp; event views)

### 4.2 90-Day Data Retention &amp; BigQuery Cost Guidance
- **90-Day Maximum Retention:** Storage Intelligence linked datasets retain up to **90 days** of historical snapshots and activity/event records.
- **Always Scope High-Volume Activity Queries:** When running ad-hoc Explores on `object_events`, `bucket_activity`, `project_activity`, or `bucket_region_activity`, start with a bounded date filter (`7 days`, `14 days`, or `30 days`) or launch one of the built-in Quick Starts (which include bounded date windows and safe row limits by default).
- **Lightweight Formatting &amp; Navigation:** Dynamic binary storage units (`B` &rarr; `PiB`) are formatted cleanly in Looker Liquid (`html:`) without injecting extra `CASE WHEN` expressions into BigQuery `GROUP BY` clauses, and the navigation bar avoids scanning Storage Intelligence tables whenever `Project name`/`Project ID` are unfiltered.

### 4.3 Implementation Details &amp; Project Structure
- **Dynamic Ephemeral Derived Tables (Non-PDT):**
  - `bucket_attributes_history`: Aggregates daily historical bucket metadata from `bucket_attributes_view`.
  - `bucket_totals_summary` *(hidden)*: Computes per-bucket ingress/egress denominators aligned via `{% condition %}` for `traffic_percentage`.
  - `bucket_history_top_rank_aux` &amp; `object_context_attributes_aux` *(hidden)*: Filter-aware helper CTEs powering ranked historical trends and context-joined object drills.
  - `dashboard_navigation` *(hidden)*: Lightweight `SELECT 1` view powering filter-preserving top bar, `Previous`/`Next`, and `Dataset Status` navigation.
  - `regions_information`, `client_error_status`, `status_values` *(hidden)*: Static reference/unpivoting CTEs for GCP geolocation mapping and HTTP response code breakdowns.
- **Repository Layout:**
  - `attributes/` — Datagroups, GeoJSON `map_layers`, and custom `value_formats`.
  - `dashboards/` — 9 LookML operational dashboards (`*.dashboard.lookml`).
  - `explores/` — 10 visible Explores (with `34` Quick Starts) + 2 hidden utility Explores.
  - `maps/` — Bundled GeoJSON files for optional air-gapped deployments.
  - `models/` — Primary `gcs_storage_intelligence.model.lkml`.
  - `views/` — 25 LookML view files covering all 12 BigQuery views, nested arrays, and helper CTEs.
  - `refinements.lkml` — Ready-to-use customer customization template.

---

## 5. Customizing Without Breaking Upgrades

### 5.1 Extending With LookML Refinements (`refinements.lkml`)
Avoid editing core view files directly so upstream Marketplace upgrades remain conflict-free. Instead, add organization-specific team ownership tags, FinOps cost estimates, or custom SLO flags inside `refinements.lkml` (complete working examples are already templated inside the file):

```lookml
view: +bucket_attributes {
  dimension: owning_team {
    label: "Owning Team"
    type: string
    description: "Extracts the owning team prefix from organization bucket naming conventions."
    sql: SPLIT(${bucket_name}, '-')[SAFE_OFFSET(0)] ;;
  }

  measure: estimated_monthly_standard_cost_usd {
    label: "Est. Monthly Storage Cost (USD)"
    type: sum
    description: "Illustrative monthly storage cost estimate ($0.020/GiB-month), independent of size_unit."
    sql: (${TABLE}.totalSize / POW(1024, 3)) * 0.020 ;;
    value_format_name: usd
  }
}
```

### 5.2 Validating Your LookML Configuration
After configuring `manifest.lkml`:
1. Open the Looker IDE in **Development Mode**.
2. Click **Validate LookML** and confirm `0` errors and `0` warnings.
3. Open the **Dataset Status** dashboard to confirm live ingestion visibility against your linked BigQuery dataset.

---

## 6. Troubleshooting &amp; FAQ

### 6.1 Common Questions &amp; Quick Fixes

| Symptom / Question | Root Cause | Resolution |
| :--- | :--- | :--- |
| **Sankey tiles show "Visualization not found"** | The Looker Marketplace Sankey visualization plugin is not installed. | Install **Sankey Visualization** from Looker Marketplace (or GitHub fallback) — see [Step 3](#step-3--install-the-sankey-visualization-required-for-2-dashboards). |
| **Period-over-Period (`*_current` / `*_previous` / `*_pop_change`) return `0` or blank** | No Period-over-Period analysis window is selected. | Add the **Period-over-Period &gt; Snapshot start range** (`analysis_date_filter`) filter (e.g., `14 days`), or open any PoP Quick Start query. |
| **GeoJSON map tiles fail to render** | The bundled local map layer `maps/regions.geojson` is missing, excluded from the model, or `property_key` / label matching is misconfigured. | Verify `/maps/regions.geojson` exists in the project, `attributes/map_layers/gcs_regions.lkml` is included via `/attributes/map_layers/*.lkml` with `file: "/maps/regions.geojson"` and `property_key: "Region"`, and region labels match `regions_information.geographic_area` (note: the optional Sankey visualization still loads hosted JavaScript unless self-hosted). |
| **`bucket_attributes` total objects differs slightly from `object_attributes` object count** | Bucket and object views can momentarily reflect staggered snapshot refreshes. | Check **Dataset Status** for the latest `eventCode = 2` (Global Metadata Refresh Complete) timestamp. |
| **`Project ID` is `NULL` on some historical buckets/events** | The project was deleted or is outside the scope of `project_attributes_view`. | Filter or inspect by `Project number` (preserved across all views) to audit orphaned/deleted project records. |
| **`Dataset Status` displays `Global` as an Event location** | `eventCode = 2` represents a multi-location global metadata completion manifest. | Expected behavior. Navigating from *Dataset Status* to bucket dashboards automatically strips `Global` so downstream tiles never show 0 rows. |
| **Specific buckets or projects are missing from dashboards** | Storage Intelligence service agent lacks IAM access or resource is outside the configured org/scope. | Open **Dataset Status &gt; Errors** and match `errorCode` (`1–6`) against the troubleshooting table below. |
| **Slow queries or high BigQuery bytes scanned on `object_events`** | Unfiltered scan over up to 90 days of granular object API logs. | Apply a relative **Request completion Time** filter (`7 days` or `14 days`) or filter by Project / Bucket. |

### 6.2 Dataset Configuration Error Codes (`error_attributes_view`)

| Code | Error Case | Actionable Remediation |
| :---: | :--- | :--- |
| **1** | Source project not in organization | Ensure `projectErrorRecord.projectNumber` belongs to the configured Google Cloud organization. |
| **2** | Bucket authorization error | Grant the Storage Intelligence service agent (`bucketErrorRecord.serviceAccount`) IAM permissions to ingest objects for `bucketErrorRecord.bucketName`. |
| **3** | Destination project not in organization | Add the BigQuery destination project to the organization. |
| **4** | Source project Storage Intelligence error | Verify [Storage Intelligence](https://cloud.google.com/storage/docs/storage-intelligence/configure-and-manage-storage-intelligence) is enabled for the source project. |
| **5** | Bucket Storage Intelligence error | Verify [Storage Intelligence](https://cloud.google.com/storage/docs/storage-intelligence/configure-and-manage-storage-intelligence) is configured for the specific bucket. |
| **6** | Activity access authentication error | Grant IAM permissions to the service agent to allow ingestion of **activity data** for the bucket. |

---

## 7. BigQuery Schema Reference (12 Views + Regions CTE)

This block queries the following **12 official Storage Intelligence BigQuery views** (expand any section below to inspect every column and nested `RECORD` field):

- `bucket_attributes_view` &amp; `bucket_attributes_latest_snapshot_view`
- `object_attributes_view` &amp; `object_attributes_latest_snapshot_view`
- `object_contexts_catalog_view`
- `project_attributes_view`
- `bucket_activity_view`
- `project_activity_view`
- `bucket_region_activity_view`
- `object_events_view`
- `events_view`
- `error_attributes_view`

<details>
<summary><b>1. Bucket Metadata — <code>bucket_attributes_view</code> &amp; <code>bucket_attributes_latest_snapshot_view</code></b></summary>
<div style="text-align: justify; line-height: 1.5;">
<p>Latest and historical bucket-level metadata, IAM/encryption settings, lifecycle/Autoclass flags, soft-delete policies, labels, tags, object counts, and total storage bytes:</p>
<ul>
    <li><b>snapshotTime</b>: The time of the bucket metadata snapshot refresh in <a href="https://datatracker.ietf.org/doc/html/rfc3339">RFC 3339</a> format. All records from the same snapshot refresh share this value.</li>
    <li><b>name</b>: The name of the bucket.</li>
    <li><b>location</b>: The location where object data resides. See <a href="https://cloud.google.com/storage/docs/locations">Cloud Storage bucket locations</a>.</li>
    <li><b>project</b>: The project number of the project the bucket belongs to.</li>
    <li><b>storageClass</b>: The bucket's default storage class. See <a href="https://cloud.google.com/storage/docs/storage-classes">Storage classes</a>.</li>
    <li><b>lifecycle</b>: A boolean indicating if the bucket has a <a href="https://cloud.google.com/storage/docs/lifecycle">lifecycle configuration</a>.</li>
    <li><b>metageneration</b>: The metadata generation of this bucket.</li>
    <li><b>timeCreated</b>: The creation time of the bucket in <a href="https://datatracker.ietf.org/doc/html/rfc3339">RFC 3339</a> format.</li>
    <li><b>iamConfiguration</b>: The IAM configuration for the bucket.
        <ul>
            <li><b>iamConfiguration.publicAccessPrevention</b>: Status of <a href="https://cloud.google.com/storage/docs/public-access-prevention">public access prevention</a> ("inherited" or "enforced").</li>
            <li><b>iamConfiguration.uniformBucketLevelAccess</b>: Uniform bucket-level access configuration.
                <ul>
                    <li><b>iamConfiguration.uniformBucketLevelAccess.enabled</b>: Whether <a href="https://cloud.google.com/storage/docs/uniform-bucket-level-access">uniform bucket-level access</a> is enabled.</li>
                </ul>
            </li>
        </ul>
    </li>
    <li><b>autoclass</b>: The bucket's <a href="https://cloud.google.com/storage/docs/autoclass">Autoclass configuration</a>.
        <ul>
            <li><b>autoclass.enabled</b>: Whether Autoclass is enabled.</li>
            <li><b>autoclass.toggleTime</b>: The last time Autoclass was enabled or disabled.</li>
        </ul>
    </li>
    <li><b>softDeletePolicy</b>: Defines the retention period for soft-deleted objects.
        <ul>
            <li><b>softDeletePolicy.effectiveTime</b>: The time from which the current policy (or a stricter one) became effective.</li>
            <li><b>softDeletePolicy.retentionDurationSeconds</b>: Retention period in seconds (between 604,800 and 7,776,000).</li>
        </ul>
    </li>
    <li><b>resourceTags</b>: The bucket's <a href="https://cloud.google.com/storage/docs/tags-and-labels#tags">Tags</a> for access control.
        <ul>
            <li><b>resourceTags.key</b>: The tag key.</li>
            <li><b>resourceTags.value</b>: The tag value.</li>
        </ul>
    </li>
    <li><b>labels</b>: User-provided <a href="https://cloud.google.com/storage/docs/tags-and-labels#bucket-labels">bucket labels</a> (key-value pairs).
        <ul>
            <li><b>labels.key</b>: The label key.</li>
            <li><b>labels.value</b>: The label value.</li>
        </ul>
    </li>
    <li><b>public <small>(Deprecated)</small></b>: Indicates whether a bucket is publicly accessible. Use <code>iamConfiguration</code> instead.
        <ul>
            <li><b>public.bucketPolicyOnly <small>(Deprecated)</small></b>: Indicates whether uniform bucket-level access is enabled, which prevents access through object-level ACLs.</li>
            <li><b>public.publicAccessPrevention <small>(Deprecated)</small></b>: Indicates whether public access to the bucket is prevented.</li>
        </ul>
    </li>
    <li><b>tags <small>(Deprecated)</small></b>: User-defined key-value pairs associated with the bucket. Use <code>resourceTags</code> instead.
        <ul>
            <li><b>tags.tagMap <small>(Deprecated)</small></b>: Contains the map of tag keys and values.</li>
            <li><b>tags.tagMap.key <small>(Deprecated)</small></b>: The key of a tag.</li>
            <li><b>tags.tagMap.value <small>(Deprecated)</small></b>: The value of a tag.</li>
            <li><b>tags.lastUpdatedTime <small>(Deprecated)</small></b>: Indicates the last time the tags were updated.</li>
        </ul>
    </li>
    <li><b>versioning</b>: Whether or not the bucket has versioning enabled. For more information, see <a href="https://cloud.google.com/storage/docs/object-versioning">Object Versioning</a>.</li>
    <li><b>retentionPeriod</b>: The retention period of the bucket's retention policy in seconds.</li>
    <li><b>retentionMode</b>: The retention mode of the bucket's retention policy. The possible values are <code>Locked</code> or <code>Unlocked</code>.</li>
    <li><b>objectRetentionEnabled</b>: Whether Object Retention Lock is enabled on a bucket. If <code>True</code>, objects in the bucket can have object-level retention configurations.</li>
    <li><b>defaultEventBasedHold</b>: Whether a bucket has a default event-based hold property enabled (<code>True</code> or <code>False</code>).</li>
    <li><b>enforcedEncryptionAllowedTypes</b>: The encryption types allowed on the bucket: <code>GMEK</code> (Google-owned and Google-managed encryption keys), <code>CMEK</code> (customer-managed encryption keys), or <code>CSEK</code> (customer-supplied encryption keys).</li>
    <li><b>defaultEncryptionType</b>: The default encryption type of the bucket. If <code>encryption.defaultKmsKeyName</code> is set, this value is <code>CMEK</code>; otherwise it is <code>GMEK</code>.</li>
    <li><b>defaultKmsKeyName</b>: The default Cloud Key Management Service key configured for new objects in the bucket.</li>
    <li><b>objectCount</b>: The total number of objects in the bucket.</li>
    <li><b>totalSize</b>: The total size of the bucket in bytes.</li>
</ul>
</div>
</details>

<details>
<summary><b>2. Object Metadata — <code>object_attributes_view</code> &amp; <code>object_attributes_latest_snapshot_view</code></b></summary>
<div style="text-align: justify; line-height: 1.5;">
<p>Granular object-level metadata, storage classes, versioning/soft-delete timestamps, encryption keys, retention locks, contexts, BigQuery ObjectRefs, and public access security insights:</p>
<ul>
    <li><b>snapshotTime</b>: The time of the object metadata snapshot refresh in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format. All records generated from the same snapshot refresh have the same <code>snapshotTime</code>.</li>
    <li><b>bucket</b>: The name of the bucket containing this object.</li>
    <li><b>name</b>: The name of the object.</li>
    <li><b>size</b>: <a href="https://datatracker.ietf.org/doc/html/rfc7230#section-3.3.2" target="_blank">Content-Length</a> of the data in bytes.</li>
    <li><b>storageClass</b>: Storage class of the object.</li>
    <li><b>generation</b>: The content <a href="https://cloud.google.com/storage/docs/metadata#generation-number" target="_blank">generation</a> of this object. Used for object versioning.</li>
    <li><b>metageneration</b>: The version of the metadata for this object at this generation. Used for preconditions and for detecting changes in metadata.</li>
    <li><b>contentType</b>: <a href="https://datatracker.ietf.org/doc/html/rfc7231#section-3.1.1.5" target="_blank">Content-Type</a> of the object data. If an object is stored without a Content-Type, it is served as <code>application/octet-stream</code>.</li>
    <li><b>contentEncoding</b>: <a href="https://datatracker.ietf.org/doc/html/rfc7231#section-3.1.2.2" target="_blank">Content-Encoding</a> of the object data.</li>
    <li><b>contentDisposition</b>: <a href="https://datatracker.ietf.org/doc/html/rfc6266" target="_blank">Content-Disposition</a> of the object data.</li>
    <li><b>contentLanguage</b>: <a href="https://cloud.google.com/storage/docs/metadata#content-language" target="_blank">Content-Language</a> of the object data.</li>
    <li><b>timeCreated</b>: The creation time of the object in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
    <li><b>updated</b>: The <a href="https://cloud.google.com/storage/docs/metadata#modification-time" target="_blank">modification time</a> of the object metadata in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
    <li><b>timeDeleted</b>: The time the object was deleted in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format. Returned only if the version is a <a href="https://cloud.google.com/storage/docs/object-versioning" target="_blank">noncurrent version</a>.</li>
    <li><b>timeStorageClassUpdated</b>: The time at which the object's storage class was last changed.</li>
    <li><b>customTime</b>: A user-specified timestamp for the object in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
    <li><b>crc32c</b>: CRC32c checksum, as described in <a href="https://datatracker.ietf.org/doc/html/rfc4960#appendix-B" target="_blank">RFC 4960, Appendix B</a>; encoded using <a href="https://datatracker.ietf.org/doc/html/rfc4648#section-4" target="_blank">base64</a>.</li>
    <li><b>md5Hash</b>: MD5 hash of the data, encoded using <a href="https://datatracker.ietf.org/doc/html/rfc4648#section-4" target="_blank">base64</a>. This field is not present for composite objects.</li>
    <li><b>etag</b>: HTTP 1.1 <a href="https://datatracker.ietf.org/doc/html/rfc7232#section-2.3" target="_blank">Entity tag</a> for the object.</li>
    <li><b>componentCount</b>: Returned for <a href="https://cloud.google.com/storage/docs/composite-objects" target="_blank">composite objects</a> only. The number of non-composite objects in the composite object.</li>
    <li><b>kmsKeyName</b>: The Cloud KMS resource name of the <a href="https://cloud.google.com/storage/docs/encryption/customer-managed-keys" target="_blank">customer-managed encryption key</a> used to encrypt the object.</li>
    <li><b>temporaryHold</b>: Whether or not the object is subject to a <a href="https://cloud.google.com/storage/docs/object-holds#hold-types" target="_blank">temporary hold</a>.</li>
    <li><b>eventBasedHold</b>: Whether or not the object is subject to an <a href="https://cloud.google.com/storage/docs/object-holds#hold-types" target="_blank">event-based hold</a>.</li>
    <li><b>retentionExpirationTime</b>: The earliest time that the object can be deleted, based on <a href="https://cloud.google.com/storage/docs/object-lock" target="_blank">retention configurations</a>.</li>
    <li><b>softDeleteTime</b>: If this object has been soft-deleted, this is the time at which it became soft-deleted.</li>
    <li><b>hardDeleteTime</b>: The time when the object will no longer be restorable. Set only for soft-deleted objects.</li>
    <li><b>metadata</b>: User-provided metadata, in key/value pairs.
        <ul>
            <li><b>metadata.key</b>: An individual metadata entry key.</li>
            <li><b>metadata.value</b>: An individual metadata entry value.</li>
        </ul>
    </li>
    <li><b>selfLink</b>: A URL for this object.</li>
    <li><b>mediaLink</b>: A URL for downloading the object's data.</li>
    <li><b>location</b>: The location of the bucket. Object data for objects in the bucket resides in physical storage within this location.</li>
    <li><b>project</b>: The project number of the project the bucket belongs to.</li>
    <li><b>contexts</b>: Contexts attached to an object, in key-value pairs.
        <ul>
            <li><b>contexts.key</b>: The key for the context entry (for example, <code>google:annotation:label-detector-v1</code>).</li>
            <li><b>contexts.value</b>: The string value associated with the context key.</li>
            <li><b>contexts.type</b>: The type of the context entry.</li>
            <li><b>contexts.createTime</b>: The creation time of the context entry.</li>
            <li><b>contexts.updateTime</b>: The update time of the context entry.</li>
        </ul>
    </li>
    <li><b>ref</b>: A BigQuery <code>ObjectRef</code> value referencing the Cloud Storage object.
        <ul>
            <li><b>ref.uri</b>: The URI referencing the object.</li>
            <li><b>ref.version</b>: The version of the reference.</li>
            <li><b>ref.authorizer</b>: The authorizer of the reference.</li>
            <li><b>ref.details</b>: Additional details for the reference.</li>
        </ul>
    </li>
    <li><b>securityInsights</b>: Provides the public access status of the object, indicating whether it is publicly readable or writable.
        <ul>
            <li><b>securityInsights.publicAccessInsight</b>: Insights regarding the public accessibility of the object.</li>
            <li><b>securityInsights.publicAccessInsight.readPublicAccess</b>: Indicates whether the object has public read access.</li>
            <li><b>securityInsights.publicAccessInsight.writePublicAccess</b>: Indicates whether the object has public write access.</li>
            <li><b>securityInsights.publicAccessInsight.readPublicAccessSource</b>: The source of the public read access configuration.</li>
        </ul>
    </li>
    <li><b>retentionExpirationTimeSource</b>: Source of <code>retentionExpirationTime</code>.</li>
    <li><b>retainUntilTime</b>: Indicates the time set by the object-level retention policy configuration, reflecting only the object-level setting. The effective date until which the object is retained is provided in the <code>retentionExpirationTime</code> field.</li>
    <li><b>retainUntilTimeLockStatus</b>: Lock status of <code>retainUntilTime</code>, as set by the object-level retention policy configuration.</li>
    <li><b>encryptionType</b>: The encryption type of the object: <code>GMEK</code> (Google-owned and Google-managed encryption keys), <code>CMEK</code> (customer-managed encryption keys), or <code>CSEK</code> (customer-supplied encryption keys).</li>
</ul>
</div>
</details>

<details>
<summary><b>3. Object Contexts Catalog — <code>object_contexts_catalog_view</code></b></summary>
<div style="text-align: justify; line-height: 1.5;">
<p>Catalog of object-level context annotations and structured <code>extendedData</code> JSON payloads:</p>
<ul>
    <li><b>project</b>: The project number of the project that the bucket belongs to.</li>
    <li><b>bucket</b>: The name of the bucket containing this object.</li>
    <li><b>name</b>: The name of the object.</li>
    <li><b>generation</b>: The content generation of this object.</li>
    <li><b>location</b>: The location of the object.</li>
    <li><b>timeCreated</b>: The creation time of the object.</li>
    <li><b>contexts</b>: Array of context entries attached to the object.
        <ul>
            <li><b>contexts.key</b>: The key for the context entry (for example, <code>google:annotation:label-detector-v1</code>).</li>
            <li><b>contexts.value</b>: The string value associated with the context key.</li>
            <li><b>contexts.contextCreationTime</b>: Creation time of this specific context entry.</li>
            <li><b>contexts.contextUpdateTime</b>: Last update time of this specific context entry.</li>
            <li><b>contexts.extendedData</b>: JSON object containing structured extended data payloads for contexts (such as ML model bounding boxes and labels). This field is <code>NULL</code> if the context does not have extended data.</li>
        </ul>
    </li>
    <li><b>catalogUpdatedTime</b>: The time at which the entry in the catalog was updated.</li>
</ul>
</div>
</details>

<details>
<summary><b>4. Project Metadata — <code>project_attributes_view</code></b></summary>
<div style="text-align: justify; line-height: 1.5;">
<p>Maps Google Cloud project numbers to human-readable project IDs and project names:</p>
<ul>
    <li><b>snapshotTime</b>: The time of the project metadata snapshot refresh in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format. All records generated from the same snapshot refresh share this value.</li>
    <li><b>number</b>: The numeric Google Cloud project number.</li>
    <li><b>id</b>: The globally unique Google Cloud project ID string.</li>
    <li><b>name</b>: The human-readable display name of the project.</li>
</ul>
</div>
</details>

<details>
<summary><b>5. Bucket Activity — <code>bucket_activity_view</code></b></summary>
<div style="text-align: justify; line-height: 1.5;">
<p>Aggregated bucket-level operational insights, HTTP response counts, ingress/egress bytes, and top-5 hotspot prefixes:</p>
<ul>
    <li><b>count2xx</b>: The total number of 2xx success responses.</li>
    <li><b>count400</b>: The total number of 400 errors for bad requests.</li>
    <li><b>count401</b>: The total number of 401 errors for unauthorized requests.</li>
    <li><b>count403</b>: The total number of 403 errors for forbidden requests.</li>
    <li><b>count429</b>: The total number of 429 errors for usage limit exceeded requests.</li>
    <li><b>count4xx</b>: The total number of 4xx errors.</li>
    <li><b>count5xx</b>: The total number of 5xx errors.</li>
    <li><b>generation</b>: The bucket's generation number.</li>
    <li><b>location</b>: The location of the bucket.</li>
    <li><b>name</b>: The name of the bucket.</li>
    <li><b>project</b>: The project number.</li>
    <li><b>snapshotEndTime</b>: The snapshot's end time, in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
    <li><b>snapshotStartTime</b>: The snapshot's start time, in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
    <li><b>topPrefixes429Errors</b>: The top 5 bucket prefixes with the most 429 errors.
        <ul>
            <li><b>prefix</b>: The bucket prefix string.</li>
            <li><b>count</b>: The error count.</li>
        </ul>
    </li>
    <li><b>topPrefixesHighestOperations</b>: The top 5 bucket prefixes with the highest number of operations.
        <ul>
            <li><b>prefix</b>: The bucket prefix string.</li>
            <li><b>count</b>: The operation count.</li>
        </ul>
    </li>
    <li><b>topPrefixesRequestBytes</b>: The top 5 bucket prefixes with the highest number of requested bytes.
        <ul>
            <li><b>prefix</b>: The bucket prefix string.</li>
            <li><b>count</b>: The byte count.</li>
        </ul>
    </li>
    <li><b>topPrefixesResponseBytes</b>: The top 5 bucket prefixes with the highest number of response bytes.
        <ul>
            <li><b>prefix</b>: The bucket prefix string.</li>
            <li><b>count</b>: The byte count.</li>
        </ul>
    </li>
    <li><b>totalDeletes</b>: The total number of delete operations.</li>
    <li><b>totalLists</b>: The total number of list operations.</li>
    <li><b>totalReads</b>: The total number of read operations.</li>
    <li><b>totalRequestBytes</b>: The total number of request bytes transferred.</li>
    <li><b>totalRequests</b>: The total number of requests made on the bucket.</li>
    <li><b>totalResponseBytes</b>: The total number of response bytes transferred.</li>
    <li><b>totalUpdates</b>: The total number of update operations.</li>
    <li><b>totalWrites</b>: The total number of write operations.</li>
</ul>
</div>
</details>

<details>
<summary><b>6. Project Activity — <code>project_activity_view</code></b></summary>
<div style="text-align: justify; line-height: 1.5;">
<p>Aggregated project-level operational insights, request counts, ingress/egress bytes, and HTTP status summaries:</p>
<ul>
    <li><b>count2xx</b>: The total number of 2xx success responses.</li>
    <li><b>count400</b>: The total number of 400 errors for bad requests.</li>
    <li><b>count401</b>: The total number of 401 errors for unauthorized requests.</li>
    <li><b>count403</b>: The total number of 403 errors for forbidden requests.</li>
    <li><b>count429</b>: The total number of 429 errors for usage limit exceeded requests.</li>
    <li><b>count4xx</b>: The total number of 4xx errors.</li>
    <li><b>count5xx</b>: The total number of 5xx errors.</li>
    <li><b>project</b>: The project number.</li>
    <li><b>snapshotEndTime</b>: The snapshot's end time, in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
    <li><b>snapshotStartTime</b>: The snapshot's start time, in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
    <li><b>totalDeletes</b>: The total number of delete operations.</li>
    <li><b>totalLists</b>: The total number of list operations.</li>
    <li><b>totalReads</b>: The total number of read operations.</li>
    <li><b>totalRequestBytes</b>: The total number of request bytes transferred.</li>
    <li><b>totalRequests</b>: The total number of requests made across the project.</li>
    <li><b>totalResponseBytes</b>: The total number of response bytes transferred.</li>
    <li><b>totalUpdates</b>: The total number of update operations.</li>
    <li><b>totalWrites</b>: The total number of write operations.</li>
</ul>
</div>
</details>

<details>
<summary><b>7. Bucket Region Activity — <code>bucket_region_activity_view</code></b></summary>
<div style="text-align: justify; line-height: 1.5;">
<p>Bucket-to-caller regional transfer bytes (ingress and egress) for cross-region network optimization:</p>
<ul>
    <li><b>bucketLocation</b>: The location of the bucket.</li>
    <li><b>generation</b>: The bucket's generation number.</li>
    <li><b>name</b>: The name of the bucket.</li>
    <li><b>project</b>: The project number for the bucket.</li>
    <li><b>requestBytes</b>: The total number of bytes transferred for requests between the specified bucket and the <code>requestLocation</code>.</li>
    <li><b>requestLocation</b>: The Google Cloud location where the request originated.</li>
    <li><b>responseBytes</b>: The total number of bytes transferred for responses between the specified bucket and the <code>requestLocation</code>.</li>
    <li><b>snapshotEndTime</b>: The snapshot's end time, in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
    <li><b>snapshotStartTime</b>: The snapshot's start time, in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
</ul>
</div>
</details>

<details>
<summary><b>8. Object Activity Events — <code>object_events_view</code></b></summary>
<div style="text-align: justify; line-height: 1.5;">
<p>Event-level logs of object API requests, processing latency in microseconds, HTTP methods/status codes, 429 error reasons, and TLS metadata:</p>
<ul>
    <li><b>bucketName</b>: The name of the bucket specified in the request.</li>
    <li><b>errorReason</b>: The reason for the error (currently limited to 429 errors).</li>
    <li><b>generation</b>: The content generation of the object, used for object versioning.</li>
    <li><b>location</b>: The physical location of the object.</li>
    <li><b>objectName</b>: The name of the object specified in the request. This field can be null.</li>
    <li><b>project</b>: The project number that owns the bucket resource.</li>
    <li><b>requestBytes</b>: The number of bytes sent in the request.</li>
    <li><b>requestCompletionTimestamp</b>: The timestamp when the request was completed, in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
    <li><b>requestHost</b>: The host specified in the original request.</li>
    <li><b>requestHttpMethod</b>: The HTTP method used for the request (e.g., PUT, POST, DELETE).</li>
    <li><b>requestId</b>: The unique identifier for the request.</li>
    <li><b>requestOperation</b>: The Cloud Storage operation performed (limited to write, update, and delete operations). This field can be null.</li>
    <li><b>requestProcessingTimeMicros</b>: The time in microseconds the server took to process the request.</li>
    <li><b>requestReferrer</b>: The HTTP referrer for the request.</li>
    <li><b>responseBytes</b>: The number of bytes sent in the response.</li>
    <li><b>responseStatus</b>: The HTTP status code sent in the server's response.</li>
    <li><b>size</b>: The size of the object in bytes.</li>
    <li><b>storageClass</b>: The storage class of the object.</li>
    <li><b>timeCreated</b>: The object's creation time, in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
    <li><b>tlsVersion</b>: The TLS protocol version negotiated for the request (e.g., <code>TLSv1.3</code>), if applicable.</li>
    <li><b>cipherSuite</b>: The TLS cipher suite negotiated for the request, if applicable.</li>
</ul>
</div>
</details>

<details>
<summary><b>9. Ingestion Events Log — <code>events_view</code></b></summary>
<div style="text-align: justify; line-height: 1.5;">
<p>Pipeline refresh timestamps and manifest status codes indicating when metadata snapshots and activity journals complete:</p>
<ul>
    <li><b>eventCode</b>: The event code associated with the pipeline refresh entry:
        <ul>
            <li><b>eventCode 1</b>: Indicates that <code>manifest.viewName</code> is refreshed with all entries for the source location (<code>manifest.location</code>) within the snapshot (<code>manifest.snapshotTime</code>).</li>
            <li><b>eventCode 2</b>: Indicates that the dataset is refreshed with bucket and object metadata entries across <b>all source locations</b> for <code>globalManifest.snapshotTime</code>.</li>
            <li><b>eventCode 3</b>: Indicates that the activity data views are refreshed with all entries for the source location (<code>activityJournal.location</code> / <code>manifest.location</code>) within the activity journal window.</li>
        </ul>
    </li>
    <li><b>eventTime</b>: The time the event occurred in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
    <li><b>globalManifest</b>: Global metadata refresh details (populated for <code>eventCode 2</code>).
        <ul>
            <li><b>globalManifest.snapshotTime</b>: The ingestion completion time, in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format, for bucket and object attributes views across all source locations.</li>
        </ul>
    </li>
    <li><b>manifest</b>: Regional metadata refresh details (populated for <code>eventCode 1</code>).
        <ul>
            <li><b>manifest.location</b>: The source location (region or multi-region) of the refreshed data.</li>
            <li><b>manifest.snapshotTime</b>: The timestamp, in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format, of the refreshed snapshot.</li>
            <li><b>manifest.viewName</b>: The name of the refreshed view (e.g., <code>bucket_attributes_view</code>, <code>object_attributes_view</code>).</li>
        </ul>
    </li>
    <li><b>activityJournal</b>: Activity window refresh details (populated for <code>eventCode 3</code>).
        <ul>
            <li><b>activityJournal.location</b>: The source GCS location for the refreshed activity journal window.</li>
            <li><b>activityJournal.windowStartTime</b>: The start timestamp of the activity journal window in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
            <li><b>activityJournal.windowEndTime</b>: The end timestamp of the activity journal window in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
        </ul>
    </li>
</ul>
</div>
</details>

<details>
<summary><b>10. Configuration &amp; Ingestion Errors — <code>error_attributes_view</code></b></summary>
<div style="text-align: justify; line-height: 1.5;">
<p>Configuration preprocessing and IAM authorization errors explaining why specific projects or buckets may be missing from reports:</p>
<ul>
    <li><b>errorCode</b>: The unique numerical code for the error. See the troubleshooting table below for details.</li>
    <li><b>errorSource</b>: The source of the error. Valid value: <code>CONFIGURATION_PREPROCESSING</code>.</li>
    <li><b>errorTime</b>: The time the error occurred in <a href="https://datatracker.ietf.org/doc/html/rfc3339" target="_blank">RFC 3339</a> format.</li>
    <li><b>sourceGcsLocation</b>: The source location of the error. This field is <code>null</code> for project-level errors.</li>
    <li><b>bucketErrorRecord</b>: Data for debugging bucket-level issues.
        <ul>
            <li><b>bucketName</b>: The name of the bucket involved in the error.</li>
            <li><b>serviceAccount</b>: The service account that requires permissions for the bucket.</li>
        </ul>
    </li>
    <li><b>projectErrorRecord</b>: Data for debugging project-level issues.
        <ul>
            <li><b>projectNumber</b>: The number of the project involved in the error.</li>
            <li><b>organizationName</b>: The name of the organization the project must belong to. A value of <code>0</code> indicates the project is not in the organization.</li>
        </ul>
    </li>
</ul>
</div>
</details>

<details>
<summary><b>11. Built-in Regions Information CTE (<code>views/regions_information.view.lkml</code>)</b></summary>
<div style="text-align: justify; line-height: 1.5;">
<p>Static GCP region metadata CTE joining bucket/event locations to geographic area, location type, countries, coordinates, and bundled GeoJSON map layers:</p>
<ul>
    <li><b>location</b>: The <a href="https://cloud.google.com/storage/docs/locations" target="_blank"> location</a> of the source bucket.</li>
    <li><b>geographic_area</b>: The Geographic Area determined from the bucket's Google Cloud Storage location (Single-Region, Dual-Region, or Multi-Region), categorized into 7 geographic areas: Africa, Asia Pacific (including India and Indonesia), Australia, Europe, Middle East, North America, and South America.</li>
    <li><b>location_type</b>: The location type contingent upon the region configuration: Single-Region, Dual-Region, or Multi-Region.</li>
    <li><b>countries</b> / <b>countries_union</b>: The country or countries comprising the selected region (with European Union / United States groupings via <code>countries_union</code>).</li>
    <li><b>coordinates</b> (<b>latitude</b>, <b>longitude</b>): The geographic coordinate pair (latitude and longitude) mapped to each region.</li>
</ul>
</div>
</details>

---

## 8. v3.0.0 Highlights &amp; Support

- **Key `v3.0.0` Upgrades:** Zero-PDT architecture (`0` PDTs), pure-Liquid dynamic unit formatting (eliminating SQL `_aid` helper columns and join fan-out), 100% `primary_key: yes` coverage across all 25 views (composite keys and deterministic `SHA256` hashing on `events`), `337` contextual drill-downs, cross-Explore links &amp; GCS Console links, lightweight filter-preserving cross-dashboard navigation (top bar, `Previous`/`Next`, and `Dataset Status` CTA), curated Explore sidebar (`hidden: yes` auxiliary plumbing), unified **GCS Storage Intelligence** Explore group with `34` persona-tagged Quick Starts, and real GCS `refinements.lkml` examples.
- **Questions, Issues &amp; Feedback:** Contact **insights-customer-support@google.com** or open an issue on the GitHub repository.
