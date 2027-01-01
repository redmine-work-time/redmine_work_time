require File.expand_path('../../test_helper', __FILE__)

class WorkTimeTotalDataTest < Redmine::IntegrationTest
  def setup
    Project.find(1).enable_module!(:work_time)
    Role.find(1).add_permission!(:view_work_time_tab)

    # A time entry already exists: user=2, project=1, issue=1, spent_on=2007-03-23.
    # Add a time entry for the tests: user=2, project=3, issue=5, spent_on=2007-03-20.
    user = User.find(2)
    TimeEntry.create!(project: Project.find(3),
                      issue: Issue.find(5),
                      user: user,
                      author: user,
                      activity: TimeEntryActivity.find(9),
                      spent_on: '2007-03-20',
                      hours: 1.5)
    log_user(user.login, 'jsmith')
  end

  test "GET /work_time/total_data/:id should return CSV with time entries of all projects" do
    get '/work_time/total_data/1', params: {year: 2007, month: 3, day: 1}
    assert_response :success
    assert_equal <<-CSV, response.body
"user","relayed project","relayed ticket","project","ticket","spent time"
"John Smith","eCookbook","#1 Cannot print recipes","eCookbook","#1 Cannot print recipes",4.25
"John Smith","eCookbook Subproject 1","#5 Subproject issue","eCookbook Subproject 1","#5 Subproject issue",1.50
    CSV
  end

  test "GET /work_time/total_data/:id with prj should return CSV with time entries of the project only" do
    # Issue 5 is in project 3, not in project 1.
    get '/work_time/total_data/1', params: {year: 2007, month: 3, day: 1, prj: 1}
    assert_response :success
    assert_equal <<-CSV, response.body
"user","relayed project","relayed ticket","project","ticket","spent time"
"John Smith","eCookbook","#1 Cannot print recipes","eCookbook","#1 Cannot print recipes",4.25
    CSV
  end
end
