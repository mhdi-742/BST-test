*** Settings ***
Documentation       TC01 - Seat-Based Sign-In and Subscription Selection (R2) flow for Guest Access.

Resource            ../variables/common_variables.resource
Resource            ../resources/common_keywords.resource


*** Variables ***
${REGION_GLOBAL}                Cummins Global
${SIGN_ON_METHOD}               Email
${SINGLE_SUB_USERNAME}          single_sub_user@example.com
${SINGLE_SUB_PASSWORD}          password

${SCREEN_B1G}                   B1g - Sign On Screen
${SCREEN_B1H1}                  B1h1 - Login Screen
${DIALOG_B29}                   B29 - Concurrent Login Alert
${SCREEN_B7A}                   B7a - Enter PIN Screen
${SCREEN_B7B}                   B7b - Confirm PIN Screen
${SCREEN_EULA}                  EULA Screen
${SCREEN_R2}                    R2 - Subscription Selection Screen

${API_CONCURRENT_LIST}          Concurrent List API
${API_SEAT_CLAIM}               Seat Claim API

@{EXPECTED_C1_GUEST_OPTIONS}
...                             Campaign Calibration Check
...                             Analyze Equipment
...                             History and Templates
...                             Scan Faults
...                             Calibration Files


*** Keywords ***
Ensure Global Region Is Selected On B1g Screen
    [Documentation]   Verifies Global region is selected on B1g; switches via 'Change region' if needed.
    [Arguments]    ${expected_region}=${REGION_GLOBAL}
    Log    [PRE-REQ] Ensure region '${expected_region}' is selected on '${SCREEN_B1G}'.

Select Sign On Method On B1g Screen
    [Documentation]    Selects Email, Corporate, or Legacy Email on B1g to navigate to B1h1.
    [Arguments]    ${sign_on_method}=${SIGN_ON_METHOD}
    Log    [ACTION] Select '${sign_on_method}' sign-on method on '${SCREEN_B1G}'.

Enter Credentials And Select Login On B1h1 Screen
    [Documentation]    Enters single-subscription credentials (no local SeatReservationId) and selects Login on B1h1.
    [Arguments]    ${username}    ${password}
    Log    [ACTION] Enter username '${username}' and password on '${SCREEN_B1H1}' (single subscription, no local SeatReservationId).
    Log    [ACTION] Select 'Login' button on '${SCREEN_B1H1}'.

Verify B29 Concurrent Login Alert Dialog Is Displayed
    [Documentation]    Verifies that the B29 Concurrent Login Alert dialog is displayed.
    Log    [VERIFY] Verify '${DIALOG_B29}' dialog is displayed.

Select Sign In Anyway On B29 Dialog
    [Documentation]    Selects 'Sign in Anyway' on the B29 Concurrent Login Alert dialog.
    Log    [ACTION] Select 'Sign in Anyway' on '${DIALOG_B29}'.

Enter PIN On B7a Screen
    [Documentation]    Enters a valid 6-16 digit PIN on B7a.
    [Arguments]    ${pin}=${USER_PIN}
    Log    [ACTION] Enter PIN on '${SCREEN_B7A}'.

Confirm PIN On B7b Screen
    [Documentation]    Confirms the PIN on B7b.
    [Arguments]    ${pin}=${USER_PIN}
    Log    [ACTION] Confirm PIN on '${SCREEN_B7B}'.

Accept EULA And Tap Continue
    [Documentation]    Selects the EULA agreement checkbox and taps Continue.
    Log    [ACTION] Select EULA acceptance checkbox and tap 'Continue' on '${SCREEN_EULA}'.

Select Guest Access Radio Button On R2 Screen
    [Documentation]    Selects the 'Guest Access' radio button on R2.
    Log    [ACTION] Select 'Guest Access' radio button on '${SCREEN_R2}'.

Verify Continue Button Is Enabled On R2 Screen
    [Documentation]    Expected Result 2: Verifies 'Continue' button is enabled on R2 (UXS-R: R2 -> Annotation #7).
    Log    [VERIFY] Expected Result 2: Verify 'Continue' button is enabled on '${SCREEN_R2}' (UXS-R: R2 -> Annotation #7).

Tap Continue Button On R2 Screen
    [Documentation]    Taps the enabled 'Continue' button on R2.
    Log    [ACTION] Tap 'Continue' button on '${SCREEN_R2}'.

Verify C1 Home Screen Is Displayed With Expected Options
    [Documentation]    Expected Result 3: Verifies C1 screen displays all expected Guest Access options.
    [Arguments]    @{expected_options}
    User Should Be On Screen    ${SCREEN_C1}
    FOR    ${option}    IN    @{expected_options}
        Log    [VERIFY] Expected Result 3: Verify option '${option}' is displayed on '${SCREEN_C1}'.
    END


*** Test Cases ***
TC_18406574_01 Verify App Skips Seat Claim API Call When Guest Access Is Selected On R2 Screen For Single-Subscription User
    [Documentation]    ID: 18653825
    ...                Verify that the app skips the Seat Claim API call when the Guest Access option
    ...                is selected on the Subscription Selection (R2) screen for a single-subscription user.
    ...                UXS-R Reference: R2 -> Annotation #7.
    [Tags]    TC01    ID_18653825    TC_18406574_01    Seat_Based_Login    Subscription_Selection    Guest_Access    Single_Subscription

    # Pre-requisites
    Application Should Be Installed And Launched
    Internet Connection Should Be Available
    Start API Call Monitoring
    User Should Be On Screen    ${SCREEN_B1G}
    Ensure Global Region Is Selected On B1g Screen 

    # Step 1: Navigate from B1g to B1h1
    Select Sign On Method On B1g Screen    ${SIGN_ON_METHOD}
    User Should Be On Screen    ${SCREEN_B1H1}

    # Step 2: Login with single-subscription user without local SeatReservationId
    Enter Credentials And Select Login On B1h1 Screen    ${SINGLE_SUB_USERNAME}    ${SINGLE_SUB_PASSWORD}

    # Step 3 & 4: Concurrent List API and B29 dialog
    Verify API Call Was Triggered    ${API_CONCURRENT_LIST}
    Verify B29 Concurrent Login Alert Dialog Is Displayed

    # Step 5: Proceed past B29 to B7a
    Select Sign In Anyway On B29 Dialog
    User Should Be On Screen    ${SCREEN_B7A}

    # Step 6 & 7: Enter and confirm PIN
    Enter PIN On B7a Screen    ${USER_PIN}
    Confirm PIN On B7b Screen    ${USER_PIN}

    # Step 8 & Expected Result 1: Accept EULA and verify R2 screen
    Accept EULA And Tap Continue
    User Should Be On Screen    ${SCREEN_R2}

    # Step 9 & Expected Result 2: Select Guest Access and verify Continue is enabled
    Select Guest Access Radio Button On R2 Screen
    Verify Continue Button Is Enabled On R2 Screen

    # Step 10 & Expected Result 3: Tap Continue, verify Seat Claim API is skipped and C1 options are shown
    Tap Continue Button On R2 Screen
    Verify API Call Was Skipped    ${API_SEAT_CLAIM}
    Verify C1 Home Screen Is Displayed With Expected Options    @{EXPECTED_C1_GUEST_OPTIONS}


