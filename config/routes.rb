RedmineApp::Application.routes.draw do
  %w[
    ajax_add_tickets_input
    ajax_add_tickets_input_select
    ajax_add_tickets_insert
    ajax_done_ratio_input
    ajax_done_ratio_update
    ajax_memo_edit
    ajax_relay
    ajax_relay_input
    ajax_relay_input_select
    edit_relay
    index
    member_monthly_data
    member_monthly_data_table
    register_project_settings
    relay_total
    relay_total_data
    relay_total_data_with_act
    show
    total
    total_data
    total_data_with_act
  ].each do |action|
    match "work_time/#{action}(/:id)", :to => "work_time##{action}", :via => [:get, :post]
  end
end
