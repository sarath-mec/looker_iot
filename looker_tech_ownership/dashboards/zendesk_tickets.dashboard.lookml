- dashboard: zendesk_tickets
  title: Zendesk Tickets
  layout: newspaper
  preferred_viewer: dashboards-next
  description: Zendesk Tickets Dashboard used for Drilldown from Summary Metrics
  filters_bar_collapsed: true
  filters_location_top: false
  preferred_slug: LtjAJvB0dUulhwAA5SbuGj
  elements:
  - title: Zendesk Tickets
    name: Zendesk Tickets
    model: tech_ownership
    explore: zendesk_tickets
    type: looker_grid
    fields: [zendesk_tickets.id, zendesk_tickets.group_name, zendesk_tickets.status_category,
      zendesk_tickets.ticket_status, zendesk_tickets.priority, zendesk_tickets.via_channel,
      zendesk_tickets.assignee, zendesk_tickets.requester, zendesk_tickets.subject,
      zendesk_tickets.satisfaction_rating, zendesk_tickets.total_custom_fields,
      zendesk_tickets.age_in_days, zendesk_tickets.idle_since_days]
    sorts: [zendesk_tickets.total_custom_fields desc]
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
    series_labels: {}
    series_column_widths:
      zendesk_tickets.id: 75
      zendesk_tickets.status_bucket: 75
      zendesk_tickets.group_name: 150
      zendesk_tickets.status_category: 75
      zendesk_tickets.ticket_status: 130
      zendesk_tickets.priority: 75
      zendesk_tickets.via_channel: 75
      zendesk_tickets.total_custom_fields: 75
      zendesk_tickets.age_in_days: 75
      zendesk_tickets.idle_since_days: 75
      zendesk_tickets.assignee: 100
      zendesk_tickets.requester: 100
      zendesk_tickets.satisfaction_rating: 75
    series_cell_visualizations:
      zendesk_tickets.total_custom_fields:
        is_active: false
      zendesk_tickets.age_in_days:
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
      zendesk_tickets.idle_since_days:
        is_active: true
        palette:
          palette_id: b8e44ce6-d0e6-4bd4-b72c-ab0f595726a6
          collection_id: 7c56cc21-66e4-41c9-81ce-a60e1c3967b2
    truncate_column_names: true
    defaults_version: 1
    title_hidden: true
    listen:
      Status Bucket: zendesk_tickets.status_bucket
      Status Category: zendesk_tickets.status_category
      Ticket Status: zendesk_tickets.ticket_status
      Priority: zendesk_tickets.priority
      Group Name: zendesk_tickets.group_name
      Assignee: zendesk_tickets.assignee
      Requester: zendesk_tickets.requester
      Created Date: zendesk_tickets.created_date
      Updated Date: zendesk_tickets.updated_date
      Solved Date: zendesk_tickets.solved_date
      Satisfaction: zendesk_tickets.satisfaction_rating
      Linked Field: selected_custom_field.tag_field
      Field Count: zendesk_tickets.total_custom_fields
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
    explore: zendesk_tickets
    listens_to_filters: [Group Name, Status Category, Ticket Status, Priority]
    field: zendesk_tickets.status_bucket
  - name: Status Category
    title: Status Category
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: checkboxes
      display: popover
    model: tech_ownership
    explore: zendesk_tickets
    listens_to_filters: [Status Bucket, Group Name, Ticket Status, Priority]
    field: zendesk_tickets.status_category
  - name: Ticket Status
    title: Ticket Status
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: checkboxes
      display: popover
    model: tech_ownership
    explore: zendesk_tickets
    listens_to_filters: [Status Bucket, Status Category, Group Name, Status Category, Priority]
    field: zendesk_tickets.ticket_status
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
    explore: zendesk_tickets
    listens_to_filters: [Status Bucket, Status Category, Ticket Status, Group Name]
    field: zendesk_tickets.priority
  - name: Group Name
    title: Group Name
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: checkboxes
      display: popover
    model: tech_ownership
    explore: zendesk_tickets
    listens_to_filters: [Status Bucket, Status Category, Ticket Status, Priority]
    field: zendesk_tickets.group_name
  - name: Assignee
    title: Assignee
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: checkboxes
      display: popover
    model: tech_ownership
    explore: zendesk_tickets
    listens_to_filters: [Status Bucket, Status Category, Ticket Status, Priority, Group Name]
    field: zendesk_tickets.assignee
  - name: Requester
    title: Requester
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: tag_list
      display: popover
    model: tech_ownership
    explore: zendesk_tickets
    listens_to_filters: [Status Bucket, Status Category, Ticket Status, Priority, Group Name]
    field: zendesk_tickets.requester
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
    explore: zendesk_tickets
    listens_to_filters: []
    field: zendesk_tickets.created_date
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
    explore: zendesk_tickets
    listens_to_filters: []
    field: zendesk_tickets.updated_date
  - name: Solved Date
    title: Solved Date
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: advanced
      display: popover
      options: []
    model: tech_ownership
    explore: zendesk_tickets
    listens_to_filters: []
    field: zendesk_tickets.solved_date
  - name: Satisfaction
    title: Satisfaction
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: checkboxes
      display: popover
    model: tech_ownership
    explore: zendesk_tickets
    listens_to_filters: [Status Bucket, Status Category, Ticket Status, Priority, Group Name]
    field: zendesk_tickets.satisfaction_rating
  - name: Linked Field
    title: Linked Field
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: tag_list
      display: popover
      options: []
    model: tech_ownership
    explore: zendesk_tickets
    listens_to_filters: [Status Bucket, Status Category, Ticket Status, Priority, Group Name]
    field: selected_custom_field.tag_field
  - name: Field Count
    title: Field Count
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: advanced
      display: popover
      options: []
    model: tech_ownership
    explore: zendesk_tickets
    listens_to_filters: []
    field: zendesk_tickets.total_custom_fields
