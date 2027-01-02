require File.expand_path('../../test_helper', __FILE__)
require 'csv'

class WorkTimeMemberMonthlyDataTableTest < Redmine::IntegrationTest
  include WorkTimeRelayTotalTestSetup

  test "GET /work_time/member_monthly_data_table/:id should escape double quotes" do
    # A time entry already exists: user=2, project=1, issue=1, spent_on=2007-03-23.
    Issue.find(1).update_columns(subject: 'Cannot print "recipes", again')
    log_user('jsmith', 'jsmith')
    get '/work_time/member_monthly_data_table/1', params: {user: 2, year: 2007, month: 3, day: 1}

    assert_response :success
    dates = (Date.new(2007, 3, 1)..Date.new(2007, 3, 31)).map(&:to_s)
    assert_equal [
      ['', *dates],
      ['#1 Cannot print "recipes", again', *dates.map {|date| date == '2007-03-23' ? '4.25' : ''}],
    ], CSV.parse(response.body)
  end
end
