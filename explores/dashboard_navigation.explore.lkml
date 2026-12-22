# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Dec 16, 2026
# Modified Date: Dec 16, 2026
# Purpose: Hidden utility explore powering the filter-preserving cross-dashboard navigation bar across all 9 dashboards.
# --------------------------------------------------------------------------

include: "/views/dashboard_navigation.view.lkml"

explore: dashboard_navigation {
  persist_with: storage_intelligence_metadata_datagroup
  label: "Dashboard Navigation"
  hidden: yes
  description: "Internal helper explore powering the cross-dashboard filter-preserving navigation bar."
}
