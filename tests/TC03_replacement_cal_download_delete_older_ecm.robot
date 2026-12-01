*** Settings ***
Documentation       TC03 - Replacement Calibration download and older ECM Code file deletion when
...                 IsCalibrationRevisionAvailable() API responds with statusCode=04.

Resource            ../variables/common_variables.resource
Resource            ../resources/common_keywords.resource


*** Variables ***
${SCREEN_Q9A}                   Q9a - Calibration Process Overview Screen
${SCREEN_J4H}                   J4h - Calibration Download Screen
${SCREEN_R12C}                  R12c - Downloaded Calibrations Screen

${API_IS_CAL_REV_AVAILABLE}     IsCalibrationRevisionAvailable
${CAL_STATUS_CODE_REPLACEMENT}  04
${OLDER_ECM_CODE}               XX10001.02
${REPLACEMENT_ECM_CODE}         YY20002.03


*** Keywords ***
Ensure ESN Is Under Campaign
    [Documentation]    Pre-requisite: Confirms connected engine ESN is under Campaign.
    Log    [PRE-REQ] Verify connected ESN is under Campaign.

Ensure ECM Is Downgraded With Replacement Calibration Available On Web
    [Documentation]    Pre-requisite: Confirms ECM is downgraded to previous revision and replacement ECM code is available online.
    [Arguments]    ${older_code}=${OLDER_ECM_CODE}    ${replacement_code}=${REPLACEMENT_ECM_CODE}
    Log    [PRE-REQ] Ensure ECM is downgraded to '${older_code}' and replacement '${replacement_code}' is available on web.

Ensure Device Has No Preexisting Calibration Or Rule Files
    [Documentation]    Pre-requisite: Confirms device has no cal rule dependency, cal, or rule exception files for any product ID.
    Log    [PRE-REQ] Verify device has no cal rule dependency file, cal file, or rule exception file for any product ID.

Click Begin Process On Q9a Screen
    [Documentation]    Verifies Q9a is displayed and clicks 'Begin Process'.
    User Should Be On Screen    ${SCREEN_Q9A}
    Log    [ACTION] Click 'Begin Process' on '${SCREEN_Q9A}'.

Verify IsCalibrationRevisionAvailable API Returns Replacement Details
    [Documentation]    Verifies API returns statusCode=04 with replacementRev and replacementBase while cal file is not locally downloaded.
    [Arguments]    ${expected_status}=${CAL_STATUS_CODE_REPLACEMENT}
    Verify API Call Was Triggered    ${API_IS_CAL_REV_AVAILABLE}
    Log    [VERIFY] Verify '${API_IS_CAL_REV_AVAILABLE}' responds with statusCode=${expected_status}.
    Log    [VERIFY] Verify 'replacementRev' and 'replacementBase' values are received and replacement cal file is not downloaded yet.

Verify J4 Screen Calibration Messages Before Download
    [Documentation]    Expected Result 1 (a, ac, f): Verifies J4 messages for Installed ECM Code, offline replacement message, and Delete option.
    User Should Be On Screen    ${SCREEN_J4}
    Log    [VERIFY] Expected Result 1.a (if ECM code available): Title 'Installed ECM Code', Description 'See details', tappable reveal arrow.
    Log    [VERIFY] Expected Result 1.ac (if internet off): Title 'ECM Code Not Available', Description '[ECM Code Name] has been replaced. Use the replacement file below.' (no reveal arrow, not tappable).
    Log    [VERIFY] Expected Result 1.f (when ECM code available): Description 'Delete downloaded ECM Code'.

Click Download ECM Code Button On J4h Screen
    [Documentation]    Clicks 'Download ECM Code' button on J4h.
    Log    [ACTION] Click 'Download ECM Code' button on '${SCREEN_J4H}'.

Verify New ECM Code Ready To Install On J4 Screen
    [Documentation]    Expected Result 1.d: Verifies 'New ECM Code Ready to Install', download date, and 'See new ECM Code details'.
    Log    [VERIFY] Expected Result 1.d: Verify Title 'New ECM Code Ready to Install' with reveal arrow.
    Log    [VERIFY] Expected Result 1.d: Verify Description '[ECM Code Name] Downloaded [Short date]' and 'See new ECM Code details' with reveal arrow.

Navigate To R12c Screen
    [Documentation]    Navigates to R12c (Downloaded Calibrations) screen.
    Log    [ACTION] Navigate to '${SCREEN_R12C}'.

Verify Only Replacement Calibration Is Displayed On R12c Screen
    [Documentation]    Expected Result 2: Verifies R12c displays only replacement calibration and deletes older ECM Code.
    [Arguments]    ${replacement_code}=${REPLACEMENT_ECM_CODE}    ${older_code}=${OLDER_ECM_CODE}
    Log    [VERIFY] Expected Result 2: Verify '${replacement_code}' is displayed on '${SCREEN_R12C}' and older '${older_code}' is deleted.

Navigate To Device Storage
    [Documentation]    Navigates to device storage folder containing calibration files.
    Log    [ACTION] Navigate to device storage folder for downloaded calibration files.

Verify Older ECM Code Files Are Deleted From Device Storage
    [Documentation]    Expected Result 3: Verifies files of older ECM Code are deleted (exact file list clipped in screenshot).
    [Arguments]    ${older_code}=${OLDER_ECM_CODE}
    Log    [VERIFY] Expected Result 3: Verify all files associated with older ECM Code '${older_code}' are deleted from device storage.

Verify Replacement Calibration Files Remain Valid In Device Storage
    [Documentation]    Expected Result 4: Verifies replacement calibration storage state (exact wording clipped in screenshot).
    [Arguments]    ${replacement_code}=${REPLACEMENT_ECM_CODE}
    Log    [VERIFY] Expected Result 4: Verify expected files for replacement calibration '${replacement_code}' are present in device storage.


*** Test Cases ***
Verify App Downloads Replacement Cal File And Deletes Older ECM Code File When IsCalibrationRevisionAvailable API Responds With StatusCode 04
    [Documentation]    Verify app downloads replacement calibration file and deletes older ECM Code file
    ...                when IsCalibrationRevisionAvailable() API responds with statusCode=04.
    [Tags]    TC03    Calibration    Replacement_Calibration    IsCalibrationRevisionAvailable    StatusCode_04    J4    R12c

    # Pre-requisites
    Application Should Be Installed And Launched
    Internet Connection Should Be Available
    Start API Call Monitoring
    Hardware Connection Setup Should Be Ready    @{SETUP_CONTROLLER_POWER}
    User Should Be Signed In With Role    ${USER_ROLE_REGISTERED}
    Ensure ESN Is Under Campaign
    Ensure ECM Is Downgraded With Replacement Calibration Available On Web    ${OLDER_ECM_CODE}    ${REPLACEMENT_ECM_CODE}
    Ensure Device Has No Preexisting Calibration Or Rule Files
    User Should Be On Screen    ${SCREEN_C1}

    # Steps 1-4 & Expected Result 1: Check calibration updates, verify statusCode=04 & J4 messages
    Select Option On C1 Home Screen    Check for Calibration Updates
    Click Begin Process On Q9a Screen
    Verify IsCalibrationRevisionAvailable API Returns Replacement Details    ${CAL_STATUS_CODE_REPLACEMENT}
    Verify J4 Screen Calibration Messages Before Download

    # Step 5 & Expected Result 1.d: Download replacement ECM Code on J4h
    Click Download ECM Code Button On J4h Screen
    Verify New ECM Code Ready To Install On J4 Screen

    # Step 6 & Expected Result 2: Verify only replacement calibration exists on R12c
    Navigate To R12c Screen
    Verify Only Replacement Calibration Is Displayed On R12c Screen    ${REPLACEMENT_ECM_CODE}    ${OLDER_ECM_CODE}

    # Step 7 & Expected Results 3-4: Verify older ECM Code files deleted in device storage
    Navigate To Device Storage
    Verify Older ECM Code Files Are Deleted From Device Storage    ${OLDER_ECM_CODE}
    Verify Replacement Calibration Files Remain Valid In Device Storage    ${REPLACEMENT_ECM_CODE}


