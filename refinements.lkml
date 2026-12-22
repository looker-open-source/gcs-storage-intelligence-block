# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: March 24, 2025
# Modified Date: Dec 17, 2026
# Purpose: Template file for defining customer-specific LookML view and explore refinements without breaking Marketplace block upgrades.
# --------------------------------------------------------------------------

# views
include: "/views/*.view.lkml"
# explores
include: "/explores/*.explore.lkml"

# Use LookML refinements (`+view_name` / `+explore_name`) to extend this block with
# organization-specific FinOps cost rates, team ownership tags, or custom SLOs while
# keeping upstream Marketplace upgrades conflict-free.
# Learn more: https://cloud.google.com/looker/docs/data-modeling/learning-lookml/refinements
#
# Example 1: Add an organization-specific team ownership dimension & estimated monthly storage cost
#            measure to `bucket_attributes` without modifying the core view file:
#
#     view: +bucket_attributes {
#       dimension: owning_team {
#         label: "Owning Team"
#         type: string
#         description: "Extracts the owning team prefix from organization bucket naming conventions."
#         sql: SPLIT(${bucket_name}, '-')[SAFE_OFFSET(0)] ;;
#       }
#
#       measure: estimated_monthly_standard_cost_usd {
#         label: "Est. Monthly Storage Cost (USD)"
#         type: sum
#         description: "Illustrative monthly storage cost estimate using list Standard rate ($0.020/GiB-month), independent of the active size_unit parameter."
#         sql: (${TABLE}.totalSize / POW(1024, 3)) * 0.020 ;;
#         value_format_name: usd
#       }
#     }
#
# Example 2: Add a custom SLO latency flag to `object_events`:
#
#     view: +object_events {
#       dimension: exceeds_slo_500ms {
#         label: "Exceeds 500ms SLO?"
#         type: yesno
#         description: "Flags object operations whose request processing time exceeded 500 ms."
#         sql: ${request_processing_time} > 500 ;;
#       }
#     }
#
# Example 3: Customize an Explore's display label or join an internal CMDB / cost-center lookup table:
#
#     explore: +bucket_attributes {
#       label: "GCS Buckets (Organization View)"
#     }
