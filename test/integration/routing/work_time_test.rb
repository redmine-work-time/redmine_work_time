require File.expand_path('../../../test_helper', __FILE__)

class RoutingWorkTimeTest < Redmine::RoutingTest
  ACTIONS = %w[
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
  ]

  def test_get
    ACTIONS.each do |action|
      should_route "GET /work_time/#{action}" => "work_time##{action}"
      should_route "GET /work_time/#{action}/1" => "work_time##{action}", :id => '1'
    end
  end

  def test_post
    ACTIONS.each do |action|
      should_route "POST /work_time/#{action}" => "work_time##{action}"
      should_route "POST /work_time/#{action}/1" => "work_time##{action}", :id => '1'
    end
  end
end
