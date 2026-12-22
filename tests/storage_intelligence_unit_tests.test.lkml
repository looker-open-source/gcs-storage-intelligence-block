# --------------------------------------------------------------------------
# Owner: Google Cloud Storage
# Contact Method: insights-customer-support@google.com
# Created Date: Dec 16, 2026
# Modified Date: Dec 16, 2026
# Purpose: Native LookML unit tests validating Primary Key uniqueness,
#          non-nullness, parameter branches, and core metric invariants
#          across all Storage Intelligence Explores (Gate 14).
# --------------------------------------------------------------------------

test: error_attributes_primary_key_is_unique {
  explore_source: error_attributes {
    column: primary_key {}
    column: total_errors {}
    sorts: [error_attributes.total_errors: desc]
    limit: 5
  }
  assert: primary_key_uniqueness {
    expression: ${error_attributes.total_errors} = 1 ;;
  }
  assert: primary_key_is_not_null {
    expression: NOT is_null(${error_attributes.primary_key}) ;;
  }
}

test: events_primary_key_is_unique {
  explore_source: events {
    column: primary_key {}
    column: total_events {}
    sorts: [events.total_events: desc]
    limit: 5
  }
  assert: primary_key_uniqueness {
    expression: ${events.total_events} = 1 ;;
  }
  assert: primary_key_is_not_null {
    expression: NOT is_null(${events.primary_key}) ;;
  }
}

test: object_attributes_primary_key_is_unique {
  explore_source: object_attributes {
    column: primary_key {}
    column: object_count {}
    sorts: [object_attributes.object_count: desc]
    limit: 5
  }
  assert: primary_key_uniqueness {
    expression: ${object_attributes.object_count} = 1 ;;
  }
  assert: primary_key_is_not_null {
    expression: NOT is_null(${object_attributes.primary_key}) ;;
  }
}

test: object_contexts_catalog_primary_key_is_unique {
  explore_source: object_contexts_catalog {
    column: primary_key {}
    column: object_count {}
    sorts: [object_contexts_catalog.object_count: desc]
    limit: 5
  }
  assert: primary_key_uniqueness {
    expression: ${object_contexts_catalog.object_count} = 1 ;;
  }
  assert: primary_key_is_not_null {
    expression: NOT is_null(${object_contexts_catalog.primary_key}) ;;
  }
}

test: object_events_primary_key_is_unique {
  explore_source: object_events {
    column: primary_key {}
    column: total_requests {}
    sorts: [object_events.total_requests: desc]
    limit: 5
  }
  assert: primary_key_uniqueness {
    expression: ${object_events.total_requests} = 1 ;;
  }
  assert: primary_key_is_not_null {
    expression: NOT is_null(${object_events.primary_key}) ;;
  }
}

test: bucket_attributes_core_metrics_invariants {
  explore_source: bucket_attributes {
    column: bucket_count {}
    column: object_sum {}
    column: total_storage_size {}
    limit: 1
  }
  assert: bucket_count_positive {
    expression: ${bucket_attributes.bucket_count} > 0 ;;
  }
  assert: storage_and_objects_non_negative {
    expression: ${bucket_attributes.object_sum} >= 0 AND ${bucket_attributes.total_storage_size} >= 0 ;;
  }
}

test: bucket_attributes_retention_months_branch_non_null {
  explore_source: bucket_attributes {
    column: bucket_name {}
    column: retention_duration_timeframe_selection {}
    filters: {
      field: bucket_attributes.retention_duration_timeframe
      value: "Months"
    }
    filters: {
      field: bucket_attributes.soft_delete_status
      value: "Enabled"
    }
    limit: 5
  }
  assert: months_selection_is_positive {
    expression: NOT is_null(${bucket_attributes.retention_duration_timeframe_selection}) AND ${bucket_attributes.retention_duration_timeframe_selection} > 0 ;;
  }
}

test: bucket_attributes_history_top_rank_dt_invariant {
  explore_source: bucket_attributes_history {
    column: bucket_name {}
    column: storage_rank { field: bucket_history_top_rank_aux.storage_rank }
    column: total_storage_size {}
    filters: {
      field: bucket_history_top_rank_aux.storage_rank
      value: "<=10"
    }
    sorts: [bucket_history_top_rank_aux.storage_rank: asc]
    limit: 5
  }
  assert: top_rank_within_bounds {
    expression: ${bucket_history_top_rank_aux.storage_rank} >= 1 AND ${bucket_history_top_rank_aux.storage_rank} <= 10 AND ${bucket_attributes_history.total_storage_size} >= 0 ;;
  }
}

test: bucket_region_activity_symmetric_totals_ratio {
  explore_source: bucket_region_activity {
    column: total_data_egress {}
    column: traffic_percentage {}
    column: bucket_origin_total { field: bucket_totals_summary.selected_measure }
    limit: 1
  }
  assert: overall_traffic_share_equals_100_percent {
    expression: ${bucket_region_activity.traffic_percentage} >= 0.99 AND ${bucket_region_activity.traffic_percentage} <= 1.01 ;;
  }
  assert: symmetric_origin_total_positive {
    expression: ${bucket_totals_summary.selected_measure} > 0 ;;
  }
}

test: bucket_and_project_activity_totals_invariants {
  explore_source: bucket_activity {
    column: total_requests {}
    column: total_data_egress {}
    limit: 1
  }
  assert: requests_and_egress_valid {
    expression: ${bucket_activity.total_requests} > 0 AND ${bucket_activity.total_data_egress} >= 0 ;;
  }
}

test: project_activity_totals_invariants {
  explore_source: project_activity {
    column: total_requests {}
    column: total_data_egress {}
    limit: 1
  }
  assert: project_requests_and_egress_valid {
    expression: ${project_activity.total_requests} > 0 AND ${project_activity.total_data_egress} >= 0 ;;
  }
}

test: bucket_activity_o2m_fanout_symmetric_aggregate_invariant {
  explore_source: bucket_activity {
    column: status_label { field: status_values.status_label }
    column: total_data_egress {}
    limit: 3
  }
  assert: egress_positive_under_o2m_join {
    expression: ${bucket_activity.total_data_egress} > 0 ;;
  }
}

test: object_attributes_selected_measure_objects_and_storage_invariants {
  explore_source: object_attributes {
    column: selected_measure {}
    filters: [object_attributes.aggregate_function: "total^_objects"]
    limit: 1
  }
  assert: selected_measure_objects_positive {
    expression: ${object_attributes.selected_measure} > 0 ;;
  }
}

test: dashboard_navigation_unfiltered_zero_cost_row {
  explore_source: dashboard_navigation {
    column: navigation_bar {}
    filters: [dashboard_navigation.active_dashboard: "general"]
    limit: 5
  }
  assert: navigation_bar_returns_empty_resolution_markers {
    expression: ${dashboard_navigation.navigation_bar} = "P:||N:" ;;
  }
}
