---
- dashboard: bucket_region_activity
  title: GCS Storage Intelligence - Bucket Region Activity
  preferred_viewer: dashboards-next
  style: modern
  description: ''
  preferred_slug: 03XYfpAg6gzvI7yv3hFKas
  theme_name: ''
  layout_granularity: granular
  layout: newspaper
  tabs:
  - name: ''
    label: ''
  elements:
  - title: Dashboard Navigation
    name: Dashboard Navigation
    model: gcs_storage_intelligence
    explore: dashboard_navigation
    type: single_value
    fields: [dashboard_navigation.navigation_bar]
    filters:
      dashboard_navigation.active_dashboard: bucketregionactivity
    limit: 1
    custom_color_enabled: true
    show_single_value_title: false
    show_comparison: false
    smart_single_value_size: false
    enable_conditional_formatting: false
    defaults_version: 1
    title_hidden: true
    aria_description: Cross-dashboard navigation bar preserving applicable active
      dashboard filters across GCS Storage Intelligence dashboards.
    listen:
      1 - Snapshot Start Time: dashboard_navigation.date_range_filter
      2 - Project Name: dashboard_navigation.project_name_filter
      3 - Bucket Name: dashboard_navigation.bucket_name_filter
      4 - Source Location: dashboard_navigation.location_filter
      6 - Throughput Size Unit: dashboard_navigation.throughput_size_unit_param
    row: 0
    col: 0
    width: 72
    height: 8
    tab_name: ''
  - title: 'Total # of buckets'
    name: 'Total # of buckets'
    model: gcs_storage_intelligence
    explore: bucket_region_activity
    type: single_value
    fields: [bucket_region_activity.total_buckets_current, bucket_region_activity.total_buckets_pop_change]
    limit: 500
    column_limit: 50
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: true
    comparison_type: change
    comparison_reverse_colors: false
    show_comparison_label: false
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    color_application:
      collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2
      palette_id: 5d189dfc-4f46-46f3-822b-bfb0b61777b1
    single_value_title: 'Total # of buckets'
    smart_single_value_size: false
    defaults_version: 1
    hidden_pivots: {}
    note_state: collapsed
    note_display: hover
    note_text: Displays the count of unique storage buckets with recorded regional activity during the selected period, alongside the period-over-period change.
    listen:
      2 - Project Name: project_attributes.project_name
      3 - Bucket Name: bucket_region_activity.bucket_name
      4 - Source Location: bucket_region_activity.bucket_location
      5 - Request Location: bucket_region_activity.request_location
      1 - Snapshot Start Time: bucket_region_activity.analysis_date_filter
    row: 8
    col: 6
    width: 15
    height: 4
    tab_name: ''
  - title: 'Total # of requested regions'
    name: 'Total # of requested regions'
    model: gcs_storage_intelligence
    explore: bucket_region_activity
    type: single_value
    fields: [bucket_region_activity.total_requested_locations_current, bucket_region_activity.total_requested_locations_pop_change]
    limit: 500
    column_limit: 50
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: true
    comparison_type: change
    comparison_reverse_colors: false
    show_comparison_label: false
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    single_value_title: 'Total # of requested regions'
    smart_single_value_size: false
    defaults_version: 1
    hidden_pivots: {}
    note_state: collapsed
    note_display: hover
    note_text: Displays the count of distinct Google Cloud regions from which requests originated against the selected buckets, alongside the period-over-period change.
    listen:
      2 - Project Name: project_attributes.project_name
      3 - Bucket Name: bucket_region_activity.bucket_name
      4 - Source Location: bucket_region_activity.bucket_location
      5 - Request Location: bucket_region_activity.request_location
      1 - Snapshot Start Time: bucket_region_activity.analysis_date_filter
    row: 8
    col: 21
    width: 15
    height: 4
    tab_name: ''
  - title: Total data egress
    name: Total data egress
    model: gcs_storage_intelligence
    explore: bucket_region_activity
    type: single_value
    fields: [bucket_region_activity.total_data_egress_current, bucket_region_activity.total_data_egress_pop_change]
    limit: 500
    column_limit: 50
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: true
    comparison_type: change
    comparison_reverse_colors: false
    show_comparison_label: false
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    color_application:
      collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2
      palette_id: 5d189dfc-4f46-46f3-822b-bfb0b61777b1
    single_value_title: Total data egress
    smart_single_value_size: false
    defaults_version: 1
    hidden_pivots: {}
    note_state: collapsed
    note_display: hover
    note_text: Displays the total volume of outbound data read from buckets across regional request paths during the selected period, alongside the period-over-period change.
    listen:
      2 - Project Name: project_attributes.project_name
      3 - Bucket Name: bucket_region_activity.bucket_name
      4 - Source Location: bucket_region_activity.bucket_location
      5 - Request Location: bucket_region_activity.request_location
      6 - Throughput Size Unit: bucket_region_activity.throughput_size_unit
      1 - Snapshot Start Time: bucket_region_activity.analysis_date_filter
    row: 8
    col: 36
    width: 15
    height: 4
    tab_name: ''
  - title: Total data ingress
    name: Total data ingress
    model: gcs_storage_intelligence
    explore: bucket_region_activity
    type: single_value
    fields: [bucket_region_activity.total_data_ingress_current, bucket_region_activity.total_data_ingress_pop_change]
    limit: 500
    column_limit: 50
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: true
    comparison_type: change
    comparison_reverse_colors: false
    show_comparison_label: false
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    single_value_title: Total data ingress
    smart_single_value_size: false
    defaults_version: 1
    hidden_pivots: {}
    note_state: collapsed
    note_display: hover
    note_text: Displays the total volume of inbound data written to buckets across regional request paths during the selected period, alongside the period-over-period change.
    listen:
      2 - Project Name: project_attributes.project_name
      3 - Bucket Name: bucket_region_activity.bucket_name
      4 - Source Location: bucket_region_activity.bucket_location
      5 - Request Location: bucket_region_activity.request_location
      6 - Throughput Size Unit: bucket_region_activity.throughput_size_unit
      1 - Snapshot Start Time: bucket_region_activity.analysis_date_filter
    row: 8
    col: 51
    width: 15
    height: 4
    tab_name: ''
  - title: Data Flow by Bucket and Request Location
    name: Data Flow by Bucket and Request Location
    model: gcs_storage_intelligence
    explore: bucket_region_activity
    type: marketplace_viz_sankey::sankey-marketplace
    fields: [bucket_region_activity.bucket_location, bucket_region_activity.request_location,
      bucket_region_activity.selected_measure]
    filters:
      bucket_region_activity.aggregate_function: total^_data^_egress
    sorts: [bucket_region_activity.bucket_location desc, bucket_region_activity.selected_measure
        desc]
    limit: 500
    column_limit: 50
    hidden_fields: []
    hidden_points_if_no: []
    series_labels: {}
    show_view_names: false
    color_range: ["#1A73E8", "#12B5CB", "#E52592", "#E8710A", "#F9AB00", "#7CB342",
      "#9334E6", "#80868B", "#079c98", "#A8A116", "#EA4335", "#FF8168"]
    label_type: name
    show_null_points: true
    x_axis_gridlines: false
    y_axis_gridlines: true
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    limit_displayed_rows: false
    legend_position: center
    point_style: none
    show_value_labels: false
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    defaults_version: 0
    custom_color_enabled: true
    show_single_value_title: true
    show_comparison: false
    comparison_type: value
    comparison_reverse_colors: false
    show_comparison_label: true
    enable_conditional_formatting: false
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    hidden_pivots: {}
    note_state: collapsed
    note_display: hover
    note_text: A Sankey flow diagram mapping traffic between the physical Bucket Location and the originating Request Location for the selected activity metric, highlighting cross-region data transfer patterns.
    listen:
      2 - Project Name: project_attributes.project_name
      3 - Bucket Name: bucket_region_activity.bucket_name
      4 - Source Location: bucket_region_activity.bucket_location
      5 - Request Location: bucket_region_activity.request_location
      6 - Throughput Size Unit: bucket_region_activity.throughput_size_unit
      7 - Selected Metric: bucket_region_activity.aggregate_function
      1 - Snapshot Start Time: bucket_region_activity.snapshot_start_time
    row: 12
    col: 0
    width: 72
    height: 30
    tab_name: ''
  - title: Bucket Region Traffic Distribution
    name: Bucket Region Traffic Distribution
    model: gcs_storage_intelligence
    explore: bucket_region_activity
    type: looker_grid
    fields: [bucket_region_activity.bucket_name, bucket_region_activity.project, bucket_region_activity.bucket_location,
      bucket_region_activity.request_location, bucket_region_activity.selected_measure,
      bucket_region_activity.traffic_percentage, bucket_totals_summary.selected_measure]
    filters:
      bucket_region_activity.bucket_name: ''
      bucket_region_activity.aggregate_function: total^_data^_ingress
    sorts: [bucket_region_activity.bucket_name, bucket_region_activity.selected_measure
        desc]
    limit: 500
    column_limit: 50
    show_view_names: false
    show_row_numbers: true
    transpose: false
    truncate_text: true
    hide_totals: false
    hide_row_totals: false
    size_to_fit: true
    table_theme: modern
    limit_displayed_rows: false
    enable_conditional_formatting: false
    header_text_alignment: left
    header_font_size: '12'
    rows_font_size: '12'
    conditional_formatting_include_totals: false
    conditional_formatting_include_nulls: false
    show_sql_query_menu_options: false
    show_totals: true
    show_row_totals: true
    truncate_header: false
    minimum_column_width: 75
    series_labels:
      bucket_region_activity.selected_measure: Total Requested Region
      bucket_totals_summary.selected_measure: Total Bucket Origin
    series_cell_visualizations:
      bucket_region_activity.selected_measure:
        is_active: true
      bucket_totals_summary.selected_measure:
        is_active: true
        palette:
          palette_id: ce208afd-aed6-caac-fc1a-5939fa43c151
          collection_id: f0b1d291-b612-4b2e-80d3-f2a5e41eafce
          custom_colors:
          - "#FFFFFF"
          - "#F06292"
      bucket_region_activity.traffic_percentage:
        is_active: true
    x_axis_gridlines: false
    y_axis_gridlines: true
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: true
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    legend_position: center
    point_style: none
    show_value_labels: false
    label_density: 25
    x_axis_scale: auto
    y_axis_combined: true
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    defaults_version: 1
    hidden_pivots: {}
    modern2026: true
    note_state: collapsed
    note_display: hover
    note_text: A granular breakdown of regional bucket traffic by Bucket Name, Project, Bucket Location, and Request Location. Contrasts the regional metric and traffic percentage against total bucket activity to pinpoint cross-region egress hotspots.
    listen:
      2 - Project Name: project_attributes.project_name
      3 - Bucket Name: bucket_region_activity.bucket_name
      4 - Source Location: bucket_region_activity.bucket_location
      5 - Request Location: bucket_region_activity.request_location
      6 - Throughput Size Unit: bucket_region_activity.throughput_size_unit
      7 - Selected Metric: bucket_region_activity.aggregate_function
      1 - Snapshot Start Time: bucket_region_activity.snapshot_start_time
    row: 42
    col: 0
    width: 72
    height: 18
    tab_name: ''
  - title: Previous Dashboard
    name: Previous Dashboard
    model: gcs_storage_intelligence
    explore: dashboard_navigation
    type: single_value
    fields: [dashboard_navigation.previous_button]
    filters:
      dashboard_navigation.active_dashboard: bucketregionactivity
    limit: 1
    custom_color_enabled: true
    show_single_value_title: false
    show_comparison: false
    smart_single_value_size: false
    enable_conditional_formatting: false
    defaults_version: 1
    title_hidden: true
    aria_description: Previous Dashboard preserving applicable active dashboard filters.
    listen:
      1 - Snapshot Start Time: dashboard_navigation.date_range_filter
      2 - Project Name: dashboard_navigation.project_name_filter
      3 - Bucket Name: dashboard_navigation.bucket_name_filter
      4 - Source Location: dashboard_navigation.location_filter
      6 - Throughput Size Unit: dashboard_navigation.throughput_size_unit_param
    row: 60
    col: 0
    width: 9
    height: 4
    tab_name: ''
  filters:
  - name: 1 - Snapshot Start Time
    title: 1 - Snapshot Start Time
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: advanced
      display: popover
      options: []
    model: gcs_storage_intelligence
    explore: bucket_region_activity
    listens_to_filters: []
    field: bucket_region_activity.snapshot_start_time
  - name: 2 - Project Name
    title: 2 - Project Name
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: advanced
      display: popover
    model: gcs_storage_intelligence
    explore: bucket_region_activity
    listens_to_filters: []
    field: project_attributes.project_name
  - name: 3 - Bucket Name
    title: 3 - Bucket Name
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: tag_list
      display: popover
    model: gcs_storage_intelligence
    explore: bucket_region_activity
    listens_to_filters: []
    field: bucket_region_activity.bucket_name
  - name: 4 - Source Location
    title: 4 - Source Location
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: tag_list
      display: popover
    model: gcs_storage_intelligence
    explore: bucket_region_activity
    listens_to_filters: []
    field: bucket_region_activity.bucket_location
  - name: 5 - Request Location
    title: 5 - Request Location
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: tag_list
      display: popover
    model: gcs_storage_intelligence
    explore: bucket_region_activity
    listens_to_filters: []
    field: bucket_region_activity.request_location
  - name: 6 - Throughput Size Unit
    title: 6 - Throughput Size Unit
    type: field_filter
    default_value: PiB
    allow_multiple_values: true
    required: false
    ui_config:
      type: dropdown_menu
      display: inline
    model: gcs_storage_intelligence
    explore: bucket_region_activity
    listens_to_filters: []
    field: bucket_region_activity.throughput_size_unit
  - name: 7 - Selected Metric
    title: 7 - Selected Metric
    type: field_filter
    default_value: total^_data^_egress
    allow_multiple_values: true
    required: false
    ui_config:
      type: dropdown_menu
      display: inline
    model: gcs_storage_intelligence
    explore: bucket_region_activity
    listens_to_filters: []
    field: bucket_region_activity.aggregate_function
