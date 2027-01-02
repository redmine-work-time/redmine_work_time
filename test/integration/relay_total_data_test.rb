require File.expand_path('../../test_helper', __FILE__)

class WorkTimeRelayTotalDataTest < Redmine::IntegrationTest
  include WorkTimeRelayTotalTestSetup

  test "GET /work_time/relay_total_data/:id should format hours as decimals" do
    log_user('jsmith', 'jsmith')
    get '/work_time/relay_total_data/1',
        :params => {:year => 2007, :month => 3, :day => 1}

    assert_response :success
    assert_equal 'text/csv', response.media_type
    assert_include "John Smith,eCookbook,#1 Cannot print recipes,4.25\n", response.body
    assert_not_include '17/4', response.body
  end

  test "GET /work_time/relay_total_data/:id should escape double quotes" do
    User.find(2).update_columns(firstname: 'John "JS"')
    Project.find(1).update_columns(name: 'The "Cookbook"')
    Issue.find(1).update_columns(subject: 'Cannot print "recipes", again')
    log_user('jsmith', 'jsmith')
    get '/work_time/relay_total_data/1', params: {year: 2007, month: 3, day: 1}

    assert_response :success
    assert_equal <<-CSV, response.body
user,project,ticket,spent time
"John ""JS"" Smith","The ""Cookbook""","#1 Cannot print ""recipes"", again",4.25
    CSV
  end
end
