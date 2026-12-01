*** Settings ***
Documentation       Common reusable keywords shared across all Guidanz Diagnostic Toolkit (GDTK) test cases.
...                 NOTE: Automation implementation is intentionally omitted; keywords act as
...                 structured placeholders ready for future UI/API/Mobile library binding.

Resource            ../variables/common_variables.resource


*** Keywords ***
# App Lifecycle & Pre-requisites
Application Should Be Installed And Launched
    [Documentation]   Verifies that the application is installed and launched on the device.
    [Arguments]    ${app_name}=${APP_NAME}
    Log    [PRE-REQ] Verify '${app_name}' is installed and launched on the device.

Application Should Be Installed On Mobile Device
    [Documentation]    Verifies that the application is installed on the mobile device.
    [Arguments]    ${app_name}=${APP_NAME}
    Log    [PRE-REQ] Verify '${app_name}' is installed on the mobile device.

Application Should Be Launched On Mobile Device
    [Documentation]    Verifies that the application is launched on the mobile device.
    [Arguments]    ${app_name}=${APP_NAME}
    Log    [PRE-REQ] Verify '${app_name}' is launched on the mobile device.

Internet Connection Should Be Available
    [Documentation]    Verifies that an active internet connection is available on the device.
    Log    [PRE-REQ] Verify active internet connection is available.

Hardware Connection Setup Should Be Ready
    [Documentation]    Verifies each required physical hardware component is properly connected and ready.
    [Arguments]    @{hardware_components}
    FOR    ${component}    IN    @{hardware_components}
        Log    [PRE-REQ] Verify hardware component is connected and ready: '${component}'.
    END

User Should Be Signed In With Role
    [Documentation]    Verifies user is signed in with the specified subscription/account role.
    [Arguments]    ${user_role}
    Log    [PRE-REQ] Verify user is signed in as '${user_role}'.

Kill Application
    [Documentation]    Force-stops/kills the Guidanz application process on the device.
    Log    [ACTION] Kill the Guidanz application.

Relaunch Application
    [Documentation]    Relaunches the Guidanz application after it has been killed.
    Log    [ACTION] Relaunch the Guidanz application.

Unlock Application With User PIN
    [Documentation]    Unlocks the relaunched application using the logged-in user's PIN.
    [Arguments]    ${pin}=${USER_PIN}
    Log    [ACTION] Unlock the user in the application using PIN.

# Common Navigation & UI Helpers

User Should Be On Screen
    [Documentation]    Verifies that the application is currently displaying the expected screen.
    [Arguments]    ${screen_name}
    Log    [VERIFY] Verify user is on '${screen_name}'.

Select Option On C1 Home Screen
    [Documentation]    Selects the specified tile/option on the C1 Home screen (e.g., Analyze Equipment, Check for Calibration Updates, History and Templates).
    [Arguments]    ${option_name}
    Log    [ACTION] Select '${option_name}' on '${SCREEN_C1}'.

Connect Adapter On Device
    [Documentation]    Connects the datalink adapter via the platform-specific adapter screen (B2 on Android, B4 on iOS, or PC Adapter screen).
    [Arguments]    ${adapter_context}=B2 for Android / B4 for iOS
    Log    [ACTION] Connect adapter (${adapter_context}).

Click Menu Icon On Current Screen
    [Documentation]    Clicks the menu icon on the current screen.
    Log    [ACTION] Click menu icon on the current screen.

Verify Menu Items Are Displayed
    [Documentation]    Verifies that the screen menu contains all expected menu items.
    [Arguments]    @{expected_menu_items}
    FOR    ${item}    IN    @{expected_menu_items}
        Log    [VERIFY] Verify menu item '${item}' is displayed.
    END

# Common API Verification Helpers

Start API Call Monitoring
    [Documentation]    begin capturing/monitoring outbound API calls.
    Log    [SETUP] Start monitoring application network/API calls.

Verify API Call Was Triggered
    [Documentation]    Verifies that the specified API endpoint was invoked by the application.
    [Arguments]    ${api_name}
    Log    [VERIFY] Assert '${api_name}' call was triggered.

Verify API Call Was Skipped
    [Documentation]    Verifies that the specified API endpoint was NOT invoked by the application.
    [Arguments]    ${api_name}
    Log    [VERIFY] Assert '${api_name}' call was skipped (not triggered).
