- dashboard: jira_issues
  title: JIRA Issues
  layout: newspaper
  preferred_viewer: dashboards-next
  description: JIRA Issues Dashboard used for Drilldown from Summary Metrics
  preferred_slug: WgIon0dGPZ56csBgQllmEU
  elements:
  - title: Jira Issues
    name: Jira Issues
    model: tech_ownership
    explore: jira_issues
    type: looker_grid
    fields: [jira_issues.key, jira_issues.issuetype, jira_issues.status, jira_issues.priority,
      jira_issues.project, jira_issues.assignee, jira_issues.reporter, jira_issues.summary, jira_issues.labels,
      jira_issues.age_in_days, jira_issues.idle_since_days]
    filters: {}
    sorts: [jira_issues.created_date desc]
    limit: 5000
    column_limit: 50
    show_view_names: false
    show_row_numbers: true
    transpose: false
    truncate_text: true
    hide_totals: false
    hide_row_totals: false
    size_to_fit: true
    table_theme: editable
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
    truncate_header: true
    minimum_column_width: 75
    series_column_widths:
      jira_issues.key: 110
      jira_issues.issuetype: 100
      jira_issues.status: 100
      jira_issues.priority: 100
      jira_issues.project: 150
      jira_issues.assignee: 150
      jira_issues.reporter: 150
      jira_issues.summary: 300
      jira_issues.idle_since_days: 100
      jira_issues.age_in_days: 100
    series_cell_visualizations:
      jira_issues.age_in_days:
        is_active: true
        palette:
          palette_id: 7bf6a8e6-1468-37f1-5cdc-5c6669e83042
          collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2
          custom_colors:
          - "#69B34C"
          - "#ACB334"
          - "#FAB733"
          - "#FF8E15"
          - "#FF2E0F"
      jira_issues.idle_since_days:
        is_active: true
        palette:
          palette_id: b8e44ce6-d0e6-4bd4-b72c-ab0f595726a6
          collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2
    truncate_column_names: true
    defaults_version: 1
    title_hidden: true
    listen:
      Status Bucket: jira_issues.status_bucket
      Status: jira_issues.status
      Priority: jira_issues.priority
      Project: jira_issues.project
      Assignee: jira_issues.assignee
      Created Date: jira_issues.created_date
      Updated Date: jira_issues.updated_date
      Resolved Date: jira_issues.resolved_date
    row: 0
    col: 0
    width: 24
    height: 16
  filters:
  - name: Status Bucket
    title: Status Bucket
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: checkboxes
      display: popover
    model: tech_ownership
    explore: jira_issues
    listens_to_filters: [Project, Status, Priority]
    field: jira_issues.status_bucket
  - name: Status
    title: Status
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: checkboxes
      display: popover
    model: tech_ownership
    explore: jira_issues
    listens_to_filters: [Status Bucket, Project, Priority]
    field: jira_issues.status
  - name: Priority
    title: Priority
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: checkboxes
      display: popover
    model: tech_ownership
    explore: jira_issues
    listens_to_filters: [Status Bucket, Status, Project]
    field: jira_issues.priority
  - name: Project
    title: Project
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: tag_list
      display: popover
    model: tech_ownership
    explore: jira_issues
    listens_to_filters: [Status Bucket, Status, Priority]
    field: jira_issues.project
  - name: Assignee
    title: Assignee
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: tag_list
      display: popover
    model: tech_ownership
    explore: jira_issues
    listens_to_filters: [Status Bucket, Status, Priority, Project]
    field: jira_issues.assignee
  - name: Created Date
    title: Created Date
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: advanced
      display: popover
      options: []
    model: tech_ownership
    explore: jira_issues
    listens_to_filters: []
    field: jira_issues.created_date
  - name: Updated Date
    title: Updated Date
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: advanced
      display: popover
      options: []
    model: tech_ownership
    explore: jira_issues
    listens_to_filters: []
    field: jira_issues.updated_date
  - name: Resolved Date
    title: Resolved Date
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: advanced
      display: popover
      options: []
    model: tech_ownership
    explore: jira_issues
    listens_to_filters: []
    field: jira_issues.resolved_date
