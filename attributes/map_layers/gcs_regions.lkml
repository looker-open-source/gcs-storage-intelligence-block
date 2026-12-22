# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: March 24, 2025
# Modified Date: Dec 17, 2026
# Purpose: Defines the ultra-lightweight dissolved custom geospatial map layer (`maps/regions.geojson`, ~37 KB)
#          for regional GCS Storage Intelligence visualizations.
# --------------------------------------------------------------------------

map_layer: gcs_regions {
  file: "/maps/regions.geojson"
  # url: "https://raw.githubusercontent.com/looker-open-source/gcs-storage-intelligence-block/master/maps/regions.geojson"
  property_key: "Region"
}
