# frozen_string_literal: true

# Chrome 158+ rejects the '*' origin that Capybara 3.40 passes to
# Storage.clearDataForOrigin when it resets the browser after each scenario, so
# every scenario fails with "invalid argument: * is not a valid URL".
# https://github.com/teamcapybara/capybara/issues/2865
#
# Until a Capybara release fixes this, fall back to clearing all cookies and the
# local storage of the app under test. Older Chrome versions are unaffected.
# Delete this file once Capybara is updated past 3.40.
module ChromeResetFix
  private

  def execute_cdp(cmd, params={})
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    raise unless cmd == 'Storage.clearDataForOrigin' && params[:origin] == '*'

    super('Network.clearBrowserCookies')
    clear_app_local_storage if params[:storageTypes].to_s.include?('local_storage')
  end

  def clear_app_local_storage
    origin = Capybara.app_host || Capybara.current_session.server&.base_url
    return unless origin

    execute_cdp('Storage.clearDataForOrigin', origin: origin, storageTypes: 'local_storage')
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetFix)
