require File.expand_path('../../test_helper', __FILE__)

class WorkTimeTotalDataWithActTest < Redmine::IntegrationTest
  include WorkTimeRelayTotalTestSetup

  test "GET /work_time/total_data_with_act/:id should escape double quotes" do
    # A time entry already exists: user=2, project=1, issue=1, activity=9, spent_on=2007-03-23.
    User.find(2).update_columns(firstname: 'John "JS"')
    Project.find(1).update_columns(name: 'The "Cookbook"')
    Issue.find(1).update_columns(subject: 'Cannot print "recipes", again')
    TimeEntryActivity.find(9).update_columns(name: '"UI" design')
    log_user('jsmith', 'jsmith')
    get '/work_time/total_data_with_act/1', params: {year: 2007, month: 3, day: 1}

    assert_response :success
    assert_equal <<-CSV, response.body
user,relayed project,relayed ticket,project,ticket,activity,spent time
"John ""JS"" Smith","The ""Cookbook""","#1 Cannot print ""recipes"", again","The ""Cookbook""","#1 Cannot print ""recipes"", again","""UI"" design",4.25
    CSV
  end
end
