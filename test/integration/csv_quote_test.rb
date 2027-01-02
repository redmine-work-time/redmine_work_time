require File.expand_path('../../test_helper', __FILE__)
require 'csv'

class WorkTimeCsvQuoteTest < Redmine::IntegrationTest
  include WorkTimeRelayTotalTestSetup

  def setup
    super
    # A time entry already exists: user=2, project=1, issue=1, activity=9, spent_on=2007-03-23.
    User.find(2).update_columns(firstname: 'John "JS"')
    Project.find(1).update_columns(name: 'The "Cookbook"')
    Issue.find(1).update_columns(subject: 'Cannot print "recipes", again')
    TimeEntryActivity.find(9).update_columns(name: '"UI" design')
    log_user('jsmith', 'jsmith')

    @user = 'John "JS" Smith'
    @project = 'The "Cookbook"'
    @ticket = '#1 Cannot print "recipes", again'
    @activity = '"UI" design'
    @dates = (Date.new(2007, 3, 1)..Date.new(2007, 3, 31)).map(&:to_s)
  end

  def get_csv(action)
    get "/work_time/#{action}/1", params: {user: 2, year: 2007, month: 3, day: 1}
    assert_response :success
    CSV.parse(response.body)
  end

  test "GET /work_time/member_monthly_data/:id should escape double quotes" do
    assert_equal [
      ["user", "date", "project", "ticket", "spent time"],
      *@dates.map {|date| [@user, date, @project, @ticket, date == "2007-03-23" ? "4.25" : "0.00"]},
    ], get_csv('member_monthly_data')
  end

  test "GET /work_time/member_monthly_data_table/:id should escape double quotes" do
    assert_equal [
      ["", *@dates],
      [@ticket, *@dates.map {|date| date == "2007-03-23" ? "4.25" : ""}],
    ], get_csv('member_monthly_data_table')
  end

  test "GET /work_time/total_data/:id should escape double quotes" do
    assert_equal [
      ["user", "relayed project", "relayed ticket", "project", "ticket", "spent time"],
      [@user, @project, @ticket, @project, @ticket, "4.25"],
    ], get_csv('total_data')
  end

  test "GET /work_time/total_data_with_act/:id should escape double quotes" do
    assert_equal [
      ["user", "relayed project", "relayed ticket", "project", "ticket", "activity", "spent time"],
      [@user, @project, @ticket, @project, @ticket, @activity, "4.25"],
    ], get_csv('total_data_with_act')
  end

  test "GET /work_time/relay_total_data/:id should escape double quotes" do
    assert_equal [
      ["user", "project", "ticket", "spent time"],
      [@user, @project, @ticket, "4.25"],
    ], get_csv('relay_total_data')
  end

  test "GET /work_time/relay_total_data_with_act/:id should escape double quotes" do
    assert_equal [
      ["user", "project", "ticket", "activity", "spent time"],
      [@user, @project, @ticket, @activity, "4.25"],
    ], get_csv('relay_total_data_with_act')
  end
end
