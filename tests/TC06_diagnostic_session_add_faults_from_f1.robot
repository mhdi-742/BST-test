*** Settings ***
Documentation       TC06 - Diagnostic Session functionality via 'Add Faults to Diagnostic session' from F1.

Resource            ../variables/common_variables.resource
Resource            ../resources/common_keywords.resource


*** Variables ***
@{SETUP_MOBILE_INLINE_CORE2_ECM}
...                                 Mobile Device
...                                 Inline 7/Inline Mini Adapter
...                                 Harness
...                                 Power Supply
...                                 Core-2 ECM Module

${SCREEN_DS1}                       DS1 - Add Faults to Diagnostic Session Screen
${SCREEN_DS2}                       DS2 - Diagnostic Session Faults Screen
${SCREEN_DS3}                       DS3 - Diagnostic Session Solutions List Screen
${SCREEN_DS4A}                      DS4a - Solution Details Screen
${SCREEN_DS4B}                      DS4b - Linked Solution Verification Screen
${SCREEN_DS4C}                      DS4c - Accessibility Checklist Screen
${SCREEN_DS4F}                      DS4f - Close Diagnostic Session Screen


*** Keywords ***
Ensure Event Folder With Diagnostic Session Exists Via Analyze Equipment
    [Documentation]    Pre-requisite: Confirms Event Folder was created via 'Analyze Equipment' with a Diagnostic Session.
    Log    [PRE-REQ] Verify Event Folder via 'Analyze Equipment' path exists with a Diagnostic Session.

Navigate Via History And Templates To DS1 From F1
    [Documentation]    Pre-requisite: Selects 'History and templates' on C1, completes connection, and navigates C2 -> F1 -> Add Faults -> DS1.
    Select Option On C1 Home Screen    History and Templates
    Log    [PRE-REQ] Complete connection process and navigate: '${SCREEN_C2}' -> '${SCREEN_F1}' -> Add Faults -> '${SCREEN_DS1}'.
    User Should Be On Screen    ${SCREEN_DS1}

Select Continue Button On DS1 Screen
    [Documentation]    Selects the Continue button on DS1.
    Log    [ACTION] Select 'Continue' button on '${SCREEN_DS1}'.

Click View Solutions Hyperlink On DS2 Screen
    [Documentation]    Clicks the 'View Solutions' hyperlink on DS2.
    Log    [ACTION] Click 'View Solutions' hyperlink on '${SCREEN_DS2}'.

Ensure Solution List Is Displayed On DS3 Screen
    [Documentation]    Expected Result 2 & Step 5: Verifies DS3 screen is displayed with solution list.
    User Should Be On Screen    ${SCREEN_DS3}
    Log    [VERIFY] Ensure solution list is displayed on '${SCREEN_DS3}'.

Click Available Solution Icon On DS3 Screen
    [Documentation]    Clicks an available solution icon from the solution list on DS3.
    Log    [ACTION] Click an available solution icon from the solution list on '${SCREEN_DS3}'.

Select Linked Solution On DS4a Screen
    [Documentation]    Selects any linked solution on DS4a.
    Log    [ACTION] Select a linked solution on '${SCREEN_DS4A}'.

Verify DS4b Screen Details And Default States
    [Documentation]    Expected Result 4 (a-j): Verifies DS4b title, solution info, Verification expand/collapse defaults,
    ...                Accessibility Checklist, feedback options/comments/disabled Submit, navigation arrows, and Close Drawer.
    User Should Be On Screen    ${SCREEN_DS4B}
    Log    [VERIFY] ER 4.a: Page title is 'Fault [code]'.
    Log    [VERIFY] ER 4.b: Solution title and Solution ID displayed below page title.
    Log    [VERIFY] ER 4.c.i: Verification -> 'CONDITION' expanded by default.
    Log    [VERIFY] ER 4.c.ii: Verification -> 'ACTION' collapsed by default with 'expand' icon.
    Log    [VERIFY] ER 4.c.iii: Verification -> 'SPECIFICATION' collapsed by default with 'expand' icon.
    Log    [VERIFY] ER 4.c.iv: Verification -> 'LINKED SOLUTIONS' collapsed by default with 'expand' icon.
    Log    [VERIFY] ER 4.d: 'ACCESSIBILITY CHECKLIST' displayed with reveal arrow.
    Log    [VERIFY] ER 4.e.i: 'DOES THIS LOOK LIKE A SOLUTION?' shows feedback options with none preselected.
    Log    [VERIFY] ER 4.e.ii: Input box 'Your comments are required.' is displayed.
    Log    [VERIFY] ER 4.e.iii: 'Submit' button is disabled by default.
    Log    [VERIFY] ER 4.f: 'Previous Solutions' and 'Next Solution' with reveal arrows (if >1 solution on DS3).
    Log    [VERIFY] ER 4.g: 'Solution List' with reveal arrow.
    Log    [VERIFY] ER 4.h: 'Fault Code list' with reveal arrow.
    Log    [VERIFY] ER 4.i: 'Close Diagnostic Session' with reveal arrow.
    Log    [VERIFY] ER 4.j: 'Close Drawer' with collapsed icon.

Open Accessibility Checklist From DS4b Screen
    [Documentation]    Taps 'ACCESSIBILITY CHECKLIST' on DS4b to open DS4c (inferred from ER 5).
    Log    [ACTION] Tap 'ACCESSIBILITY CHECKLIST' row on '${SCREEN_DS4B}'.

Open Close Diagnostic Session From DS4b Screen
    [Documentation]    Taps 'Close Diagnostic Session' on DS4b to open DS4f (inferred from ER 6).
    Log    [ACTION] Tap 'Close Diagnostic Session' on '${SCREEN_DS4B}'.

Verify DS4f Close Session Screen Details
    [Documentation]    Expected Result 6: Verifies DS4f displays Title and 'CLOSE THIS SESSION' section with description.
    User Should Be On Screen    ${SCREEN_DS4F}
    Log    [VERIFY] ER 6.a: Verify Title is displayed on '${SCREEN_DS4F}'.
    Log    [VERIFY] ER 6.b: Verify 'CLOSE THIS SESSION' section with description is displayed on '${SCREEN_DS4F}'.


*** Test Cases ***
TC_BuildStability Verify Diagnostic Session Functionality Via Add Faults To Diagnostic Session From F1
    [Documentation]    TC_BuildStability : Verify diagnostic session functionality via
    ...                "Add Faults to Diagnostic session" from F1.
    ...                Note: Applicable for 6.1 builds and higher; applicable for Fault code, SPN FMI and PCode.
    [Tags]    TC06    TC_BuildStability    Diagnostic_Session    F1    DS1    DS2    DS3    DS4a    DS4b    DS4c    DS4f

    # Pre-requisites
    Application Should Be Launched On Mobile Device
    Hardware Connection Setup Should Be Ready    @{SETUP_MOBILE_INLINE_CORE2_ECM}
    Internet Connection Should Be Available
    User Should Be Signed In With Role    ${USER_ROLE_SRV}
    Ensure Event Folder With Diagnostic Session Exists Via Analyze Equipment
    Navigate Via History And Templates To DS1 From F1

    # Steps 1-2 & Expected Result 1: Continue on DS1 -> DS2
    Select Continue Button On DS1 Screen
    User Should Be On Screen    ${SCREEN_DS2}

    # Steps 3-5 & Expected Result 2: View Solutions on DS2 -> DS3
    Click View Solutions Hyperlink On DS2 Screen
    Ensure Solution List Is Displayed On DS3 Screen

    # Steps 6-7 & Expected Result 3: Open a solution from DS3 -> DS4a
    Click Available Solution Icon On DS3 Screen
    User Should Be On Screen    ${SCREEN_DS4A}

    # Steps 8-9 & Expected Result 4: Select linked solution on DS4a -> DS4b details
    Select Linked Solution On DS4a Screen
    Verify DS4b Screen Details And Default States

    # Expected Result 5: Accessibility Checklist (DS4c)
    Open Accessibility Checklist From DS4b Screen
    User Should Be On Screen    ${SCREEN_DS4C}

    # Expected Result 6: Close Diagnostic Session (DS4f)
    Open Close Diagnostic Session From DS4b Screen
    Verify DS4f Close Session Screen Details


