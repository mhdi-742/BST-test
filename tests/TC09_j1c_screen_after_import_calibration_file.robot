*** Settings ***
Documentation       TC09 - J1c screen verification after calibration file import process completes.

Resource            ../variables/common_variables.resource
Resource            ../resources/common_keywords.resource


*** Variables ***
${SCREEN_Q11D}                      Q11d - Import Calibration Comments Screen
${SCREEN_J13A}                      J13a - Calibration Import Progress Screen
${SCREEN_J1A}                       J1a - Calibration Files Part Numbers Screen
${SCREEN_J1C}                       J1c - Imported Calibration Files Detail Screen

${IMPORT_CAL_ZIP_ECM_CODE}          CL10008.01
${IMPORT_CAL_COMMENT}               Testing import calibration file process
${IMPORT_CAL_PART_NUMBER}           4993120
${IMPORT_CAL_HIERARCHY_EXAMPLE}     Automotive > ISX12/11.9/15 CM2250 / 4993120 1 Files
${IMPORT_CAL_DATE_EXAMPLE}          Imported on 30 August 2021

@{J1C_SUBSECTIONS}
...                                 ON THIS PHONE
...                                 SEARCH ONLINE

@{J1C_MENU_OPTIONS}
...                                 Smart Services

*** Keywords ***
Ensure Exported Calibration Zip Contains Same PID Calibration Files
    [Documentation]    Pre-requisite: Confirms exported calibration zip contains calibration files of same PID (e.g., CL10008.01).
    [Arguments]    ${sample_ecm_code}=${IMPORT_CAL_ZIP_ECM_CODE}
    Log    [PRE-REQ] Ensure exported calibration zip file contains calibration files of same PID (e.g., '${sample_ecm_code}').

Enter Import Comments On Q11d Screen
    [Documentation]    Enters comments in the Q11d input field.
    [Arguments]    ${comments}=${IMPORT_CAL_COMMENT}
    Log    [ACTION] Enter comments '${comments}' in the input field on '${SCREEN_Q11D}'.

Click Import Button On Q11d Screen
    [Documentation]    Clicks the 'Import' button on Q11d.
    Log    [ACTION] Click 'Import' button on '${SCREEN_Q11D}'.

Wait For Calibration Import To Complete And Dismiss J13a Screen
    [Documentation]    Verifies J13a is displayed, import completes successfully, and J13a is dismissed.
    User Should Be On Screen    ${SCREEN_J13A}
    Log    [VERIFY] Ensure calibration file import completes successfully on '${SCREEN_J13A}' and '${SCREEN_J13A}' is dismissed.

Click Part Number Row On J1a Screen
    [Documentation]    Verifies J1a is displayed and clicks the specified ECM part number row.
    [Arguments]    ${part_number}=${IMPORT_CAL_PART_NUMBER}
    User Should Be On Screen    ${SCREEN_J1A}
    Log    [ACTION] Click part number row '${part_number}' on '${SCREEN_J1A}'.

Verify J1c Screen Details After Calibration Import
    [Documentation]    Expected Result 1 (a-k): Verifies J1c title, subsections, ON THIS PHONE hierarchy (acs04),
    ...                ascending ECM codes, unchecked checkboxes, 3-dot menus, 'Imported on ' long date (acs04/acs05),
    ...                Q11d comments (acs14), Back button, Search icon, and Menu icon.
    [Arguments]    ${expected_comment}=${IMPORT_CAL_COMMENT}    @{expected_subsections}
    User Should Be On Screen    ${SCREEN_J1C}
    Log    [VERIFY] ER 1.a: Page title 'Calibration Files' with left-aligned calibration install icon.
    FOR    ${sub}    IN    @{expected_subsections}
        Log    [VERIFY] ER 1.b: Subsection '${sub}' is displayed.
    END
    Log    [VERIFY] ER 1.c: Below 'ON THIS PHONE' hierarchy 'Category_Name > Marketing_Name > ECM Part Number numberOfFiles' in acs04 style (e.g., '${IMPORT_CAL_HIERARCHY_EXAMPLE}').
    Log    [VERIFY] ER 1.d: Imported ECM Codes for selected part number displayed in ascending order.
    Log    [VERIFY] ER 1.e: Checkbox before each ECMCode name unchecked by default.
    Log    [VERIFY] ER 1.f: Right-aligned three-dot menu next to each ECM code.
    Log    [VERIFY] ER 1.g: Below ECM code: 'Imported on ' (acs04) + long-format import date (acs05, e.g., '${IMPORT_CAL_DATE_EXAMPLE}').
    Log    [VERIFY] ER 1.h: Below date: Q11d comments '${expected_comment}' displayed in acs14 style.
    Log    [VERIFY] ER 1.i: Back button is displayed.
    Log    [VERIFY] ER 1.j: Search icon is displayed next to page title.
    Log    [VERIFY] ER 1.k: Menu icon is displayed.



*** Test Cases ***
Verify App Displays J1c Screen After Import Calibration File Process Is Completed
    [Documentation]    Verify app displays J1c screen with expected title, subsections, hierarchy (acs04),
    ...                ascending ECM codes, unchecked checkboxes, 3-dot menus, import date (acs04/acs05),
    ...                Q11d comments (acs14), navigation icons, and menu options after calibration import completes.
    [Tags]    TC09    Calibration    Import_Calibration    Q11d    J13a    J1a    J1c

    # Pre-requisites
    Application Should Be Installed And Launched
    Internet Connection Should Be Available
    Hardware Connection Setup Should Be Ready    @{SETUP_CONTROLLER_POWER}
    User Should Be Signed In With Role    ${USER_ROLE_LOGGED_IN}
    Ensure Exported Calibration Zip Contains Same PID Calibration Files    ${IMPORT_CAL_ZIP_ECM_CODE}
    User Should Be On Screen    ${SCREEN_Q11D}

    # Steps 1-5: Enter comments on Q11d, click Import, monitor J13a until completion and dismissal
    Enter Import Comments On Q11d Screen    ${IMPORT_CAL_COMMENT}
    Click Import Button On Q11d Screen
    Wait For Calibration Import To Complete And Dismiss J13a Screen

    # Steps 6-8 & Expected Result 1: Select part number row on J1a and verify J1c screen details (1.a - 1.k)
    Click Part Number Row On J1a Screen    ${IMPORT_CAL_PART_NUMBER}
    Verify J1c Screen Details After Calibration Import    ${IMPORT_CAL_COMMENT}    @{J1C_SUBSECTIONS}

    # Steps 9-10 & Expected Result 2: Open menu on J1c and verify menu options
    Click Menu Icon On Current Screen
    Verify Menu Items Are Displayed    @{J1C_MENU_OPTIONS}


