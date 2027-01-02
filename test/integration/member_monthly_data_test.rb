require File.expand_path('../../test_helper', __FILE__)
require 'csv'

class WorkTimeMemberMonthlyDataTest < Redmine::IntegrationTest
  include WorkTimeRelayTotalTestSetup

  test "GET /work_time/member_monthly_data/:id should escape double quotes" do
    # A time entry already exists: user=2, project=1, issue=1, spent_on=2007-03-23.
    User.find(2).update_columns(firstname: 'John "JS"')
    Project.find(1).update_columns(name: 'The "Cookbook"')
    Issue.find(1).update_columns(subject: 'Cannot print "recipes", again')
    log_user('jsmith', 'jsmith')
    get '/work_time/member_monthly_data/1', params: {user: 2, year: 2007, month: 3, day: 1}

    assert_response :success
    dates = (Date.new(2007, 3, 1)..Date.new(2007, 3, 31)).map(&:to_s)
    assert_equal [
      ['user', 'date', 'project', 'ticket', 'spent time'],
      *dates.map {|date|
        ['John "JS" Smith', date, 'The "Cookbook"', '#1 Cannot print "recipes", again', date == '2007-03-23' ? '4.25' : '0.00']
      },
    ], CSV.parse(response.body)
  end
end
