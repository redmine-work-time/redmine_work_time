require File.expand_path('../../test_helper', __FILE__)

class WorkTimeShowTest < Redmine::IntegrationTest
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

  test "GET /work_time/show/:id should show time entries of all projects" do
    get '/work_time/show/1', params: {year: 2007, month: 3, day: 23, user: 2}
    assert_response :success
    assert_select 'a.wt_iss_link[data-issue="1"]'
    assert_select 'a.wt_iss_link[data-issue="5"]'
  end

  test "GET /work_time/show/:id with another month should not show time entries of 2007-03" do
    get '/work_time/show/1', params: {year: 2007, month: 4, day: 1, user: 2}
    assert_response :success
    assert_select 'a.wt_iss_link[data-issue="1"]', 0
    assert_select 'a.wt_iss_link[data-issue="5"]', 0
  end

  test "GET /work_time/show/:id with day should show time entries of the day only in the day table" do
    # Issue 1 has a time entry on 2007-03-23, not on 2007-03-20.
    get '/work_time/show/1', params: {year: 2007, month: 3, day: 20, user: 2}
    assert_response :success
    assert_select '#time_input_table a.wt_iss_link[data-issue="1"]', 0
    assert_select '#time_input_table a.wt_iss_link[data-issue="5"]'
  end

  test "GET /work_time/show/:id with prj should show time entries of the project only" do
    get '/work_time/show/1', params: {year: 2007, month: 3, day: 23, user: 2, prj: 1}
    assert_response :success
    assert_select 'a.wt_iss_link[data-issue="1"]'
    assert_select 'a.wt_iss_link[data-issue="5"]', 0
  end

  test "GET /work_time/show/:id with prj and with_subprojects should show time entries of the subprojects too" do
    get '/work_time/show/1', params: {year: 2007, month: 3, day: 23, user: 2, prj: 1, with_subprojects: 1}
    assert_response :success
    assert_select 'a.wt_iss_link[data-issue="1"]'
    assert_select 'a.wt_iss_link[data-issue="5"]'
    assert_select 'input[name=with_subprojects][checked]'
  end

  test "GET /work_time/show/:id should show issues created on the day of all projects" do
    Issue.find(5).update_columns(author_id: 2, created_on: '2007-03-21 12:00:00')
    get '/work_time/show/1', params: {year: 2007, month: 3, day: 21, user: 2}
    assert_response :success
    assert_select '#time_input_table a.wt_iss_link[data-issue="5"]'
  end

  test "GET /work_time/show/:id with prj should show issues created on the day of the project only" do
    Issue.find(5).update_columns(author_id: 2, created_on: '2007-03-21 12:00:00')
    # Issue 5 is in project 3, not in project 1.
    get '/work_time/show/1', params: {year: 2007, month: 3, day: 21, user: 2, prj: 1}
    assert_response :success
    assert_select '#time_input_table a.wt_iss_link[data-issue="5"]', 0
  end

  test "GET /work_time/show/:id should show assigned issues of all projects" do
    Issue.find(5).update_columns(assigned_to_id: 2, start_date: '2007-03-01')
    get '/work_time/show/1', params: {year: 2007, month: 3, day: 23, user: 2}
    assert_response :success
    assert_select '#time_input_table a.wt_iss_link[data-issue="5"]'
  end

  test "GET /work_time/show/:id with prj should show assigned issues of the project only" do
    Issue.find(5).update_columns(assigned_to_id: 2, start_date: '2007-03-01')
    # Issue 5 is in project 3, not in project 1.
    get '/work_time/show/1', params: {year: 2007, month: 3, day: 23, user: 2, prj: 1}
    assert_response :success
    assert_select '#time_input_table a.wt_iss_link[data-issue="5"]', 0
  end

  test "GET /work_time/show/:id with default_current_project should show time entries of the current project only" do
    with_settings(plugin_redmine_work_time: {'default_current_project' => 'true'}) do
      # Issue 5 is in project 3, not in project 1.
      get '/work_time/show/1', params: {year: 2007, month: 3, day: 23, user: 2}
      assert_response :success
      assert_select 'a.wt_iss_link[data-issue="1"]'
      assert_select 'a.wt_iss_link[data-issue="5"]', 0
    end
  end

  test "GET /work_time/show/:id with default_current_project and prj=false should show time entries of all projects" do
    with_settings(plugin_redmine_work_time: {'default_current_project' => 'true'}) do
      get '/work_time/show/1', params: {year: 2007, month: 3, day: 23, user: 2, prj: false}
      assert_response :success
      assert_select 'a.wt_iss_link[data-issue="1"]'
      assert_select 'a.wt_iss_link[data-issue="5"]'
    end
  end

  test "GET /work_time/show/:id with default_with_subprojects should show time entries of the subprojects too" do
    with_settings(plugin_redmine_work_time: {'default_with_subprojects' => 'true'}) do
      # Issue 5 is in project 3. Project 3 is a subproject of project 1.
      get '/work_time/show/1', params: {year: 2007, month: 3, day: 23, user: 2, prj: 1}
      assert_response :success
      assert_select 'a.wt_iss_link[data-issue="1"]'
      assert_select 'a.wt_iss_link[data-issue="5"]'
      assert_select 'input[name=with_subprojects][checked]'
    end
  end

  test "GET /work_time/show/:id with default_with_subprojects and with_subprojects=0 should show time entries of the project only" do
    with_settings(plugin_redmine_work_time: {'default_with_subprojects' => 'true'}) do
      get '/work_time/show/1', params: {year: 2007, month: 3, day: 23, user: 2, prj: 1, with_subprojects: 0}
      assert_response :success
      assert_select 'a.wt_iss_link[data-issue="1"]'
      assert_select 'a.wt_iss_link[data-issue="5"]', 0
      assert_select 'input[name=with_subprojects][checked]', 0
    end
  end
end
