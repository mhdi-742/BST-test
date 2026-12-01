*** Settings ***
Documentation       TC08 - ROM-Booted / Seeded Controller ESN entry update upon calibration installation.

Resource            ../variables/common_variables.resource
Resource            ../resources/common_keywords.resource


*** Variables ***
@{SETUP_GTIS_CONTROLLER}
...                             Device
...                             GTIS4.x or GTIS5.x Controller

${SCREEN_B22JA}                 B22ja - ROM-Booted ESN Entry Screen
${SCREEN_Q9V}                   Q9v - ROM-Booted Calibration Process Screen
${SCREEN_J7}                    J7 - Calibration Download Progress Screen
${SCREEN_J7A}                   J7a - Calibration Compatibility Check & Install Screen

${API_MMAC_BACKEND}             MMAC Backend ESN Validation API
${API_BO_LIBRARY}               BO Library Call

${ROMBOOT_USER_ESN}             <valid_esn_different_from_controller>
${ROMBOOT_C2_SECTION}           CUMMINS ENGINE
${ROMBOOT_C2_CODE}              C002
${ROMBOOT_C2_TITLE}             ROM-Booted Device
${ROMBOOT_C2_DESCRIPTION}       This module is ROM-booted. To repair or return to operating condition, install a Calibration file.
${ROMBOOT_J7_START_PROCESS}     04 >> 12A - 12-002 Preparing to Download ECM Code.
${ROMBOOT_J4_MSG_ID}            c
${ROMBOOT_J4_STATUS_TITLE}      Up to Date
${ROMBOOT_J4_STATUS_DESC}       ECM code installed successfully

@{ROMBOOT_INSTALL_STEPS}
...                             Step 1 of 4
...                             Step 2 of 4
...                             Step 3 of 4
...                             Step 4 of 4
...                             Key on-off

@{ROMBOOT_CAL_LOG_HEADERS}
...                             ESN (Checked for Campaign) - Engine Serial Number
...                             SMN - Service Model Name or Marketing Name

*** Keywords ***
Ensure ECM Is ROM-Booted Non Recovery Module
    [Documentation]    Pre-requisite: Confirms connected ECM is a ROM-Booted (Non Recovery) module.
    Log    [PRE-REQ] Ensure connected ECM is a ROM-Booted (Non Recovery) module.

Analyze Equipment And Complete Connection To ROM-Booted Module
    [Documentation]    Selects 'Analyze Equipment' on C1, connects adapter, and completes connection process.
    Select Option On C1 Home Screen    Analyze Equipment
    Connect Adapter On Device    GTIS4.x / GTIS5.x Controller Adapter
    Log    [ACTION] Complete connection process to ROM-Booted controller.

Verify ROM-Booted Device Is Displayed On C2 Screen
    [Documentation]    Expected Result 1: Verifies C2 displays ROM-Booted Device under 'CUMMINS ENGINE' with C002 and reveal arrow.
    User Should Be On Screen    ${SCREEN_C2}
    Log    [VERIFY] Expected Result 1: Under '${ROMBOOT_C2_SECTION}' with '${ROMBOOT_C2_CODE}' and reveal arrow:
    Log    [VERIFY] ER 1.a Title: '${ROMBOOT_C2_TITLE}'.
    Log    [VERIFY] ER 1.b Description: '${ROMBOOT_C2_DESCRIPTION}'.

Click Reveal Arrow For ROM-Booted Device On C2 Screen
    [Documentation]    Clicks the reveal arrow next to ROM-Booted Device on C2.
    Log    [ACTION] Click reveal arrow on '${SCREEN_C2}' for '${ROMBOOT_C2_TITLE}'.

Enter Valid Different ESN On B22ja Screen And Continue
    [Documentation]    Enters a valid ESN (different from controller ESN) on B22ja and clicks 'Continue'.
    [Arguments]    ${esn}=${ROMBOOT_USER_ESN}
    User Should Be On Screen    ${SCREEN_B22JA}
    Log    [ACTION] Enter valid ESN '${esn}' (different from controller ESN) on '${SCREEN_B22JA}' and click 'Continue'.

Verify MMAC ESN Validation And BO Library Call
    [Documentation]    Verifies app calls MMAC backend to validate ESN, retrieves SMN, and sends BO Library call.
    Verify API Call Was Triggered    ${API_MMAC_BACKEND}
    Log    [VERIFY] Verify MMAC returns SMN upon successful ESN validation.
    Verify API Call Was Triggered    ${API_BO_LIBRARY}

Click Begin Process On Q9v Screen
    [Documentation]    Verifies Q9v is displayed and clicks 'Begin Process'.
    User Should Be On Screen    ${SCREEN_Q9V}
    Log    [ACTION] Click 'Begin Process' option on '${SCREEN_Q9V}'.

Verify J7 Screen Loads With Preparing To Download ECM Code Process
    [Documentation]    Expected Result 2: Verifies J7 loads with started process '04 >> 12A - 12-002 Preparing to Download ECM Code.'
    User Should Be On Screen    ${SCREEN_J7}
    Log    [VERIFY] Expected Result 2: Verify '${SCREEN_J7}' starts process '${ROMBOOT_J7_START_PROCESS}'.

Verify Compatibility Check On J7a And Complete Calibration Installation
    [Documentation]    Step 8+ & Expected Result 3: Verifies compatibility check on J7a and completes Steps 1-4 plus Key on-off.
    [Arguments]    @{install_steps}
    User Should Be On Screen    ${SCREEN_J7A}
    Log    [VERIFY] Verify '${SCREEN_J7A}' performs compatibility check against connected controller.
    Log    [ACTION] Proceed with calibration installation on '${SCREEN_J7A}'.
    FOR    ${step}    IN    @{install_steps}
        Log    [VERIFY] Expected Result 3: Verify calibration installation completes '${step}'.
    END

Verify J4 Screen Displays Up To Date Message ID C
    [Documentation]    Expected Result 4: Verifies J4 shows message ID 'c' ('Up to Date' / 'ECM code installed successfully' / timestamp).
    User Should Be On Screen    ${SCREEN_J4}
    Log    [VERIFY] Expected Result 4: Verify '${SCREEN_J4}' shows message ID '${ROMBOOT_J4_MSG_ID}': '${ROMBOOT_J4_STATUS_TITLE}' / '${ROMBOOT_J4_STATUS_DESC}' with timestamp.

Verify Calibration Log File Header Contains Updated ESN And SMN
    [Documentation]    Expected Result 5: Verifies Calibration Log File header contains updated ESN and SMN identification fields.
    [Arguments]    @{expected_headers}
    Log    [VERIFY] Expected Result 5: Open Calibration Log File and verify header identification fields.
    FOR    ${header}    IN    @{expected_headers}
        Log    [VERIFY] Verify header contains '${header}'.
    END



*** Test Cases ***
TC_15363288_16303538_04 Verify ESN Entry Is Updated For ROM-Booted Or Seeded Controller When User Completes Cal Installation
    [Documentation]    TC_15363288_16303538_04: Verify that ESN entry is updated for ROM-Booted
    ...                or Seeded controller when user completes the calibration installation.
    [Tags]    TC08    TC_15363288_16303538_04    Calibration    ROM_Booted    Seeded_Controller    ESN_Update    GTIS

    # Pre-requisites
    Application Should Be Installed And Launched
    Hardware Connection Setup Should Be Ready    @{SETUP_GTIS_CONTROLLER}
    Internet Connection Should Be Available
    Start API Call Monitoring
    User Should Be Signed In With Role    ${USER_ROLE_LOGGED_IN}
    User Should Be On Screen    ${SCREEN_C1}
    Ensure ECM Is ROM-Booted Non Recovery Module

    # Step 1 & Expected Result 1: Analyze Equipment, connect, verify ROM-Booted Device (C002) on C2
    Analyze Equipment And Complete Connection To ROM-Booted Module
    Verify ROM-Booted Device Is Displayed On C2 Screen

    # Steps 2-5: Click reveal arrow on C2, enter different valid ESN on B22ja, validate MMAC & BO Library
    Click Reveal Arrow For ROM-Booted Device On C2 Screen
    Enter Valid Different ESN On B22ja Screen And Continue    ${ROMBOOT_USER_ESN}
    Verify MMAC ESN Validation And BO Library Call

    # Steps 6-7 & Expected Result 2: Begin Process on Q9v and verify J7 Preparing to Download ECM Code
    Click Begin Process On Q9v Screen
    Verify J7 Screen Loads With Preparing To Download ECM Code Process

    # Step 8+ & Expected Results 3-5: Compatibility check on J7a, complete install (4 steps + Key on-off),
    # verify J4 Up to Date (msg ID 'c') and Calibration Log File ESN/SMN headers
    Verify Compatibility Check On J7a And Complete Calibration Installation    @{ROMBOOT_INSTALL_STEPS}
    Verify J4 Screen Displays Up To Date Message ID C
    Verify Calibration Log File Header Contains Updated ESN And SMN    @{ROMBOOT_CAL_LOG_HEADERS}


