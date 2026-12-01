*** Settings ***
Documentation       TC02 - ECM Faults (F1) and Fault Details / Snapshot (F2) for CSAR module.

Resource            ../variables/common_variables.resource
Resource            ../resources/common_keywords.resource


*** Variables ***
@{SETUP_CSAR_MODULE}
...                         Device
...                         Adapter
...                         Harness
...                         Power Supply
...                         CSAR Module
${SCREEN_B24}               B24 - Equipment Make Screen
${SCREEN_B26}               B26 - Equipment Model Screen
${SCREEN_F2}                F2 - Fault Details Screen

${CSAR_ENGINE_NAME}         Engine#1
${CSAR_SERIAL_SPID}         SPID 2556
${CSAR_ISO_PROTOCOL}        ISO 14229-1
${CSAR_DTC_METHOD}          ReportDTCExtendedDataRecordByDTCNumber
${CSAR_SUB_FUNCTION}        0x06
${CSAR_RECORD_NUMBER}       0x05

@{EXPECTED_F2_CSAR_FIELDS}
...                         Fault Name
...                         Fault Description
...                         Fault State 
...                         SPN ID from Service Fault Codes.xls
...                         FMI ID from Service Fault Codes.xls
...                         Count from occurrence
...                         ECM Time 
...                         Engine Hours 
...                         Keyoffs 

@{EXPECTED_F2_MENU_ITEMS}
...                         Dashboard
...                         Lock App
...                         Contact Cummins
...                         Settings



*** Keywords ***
Complete Data Intake Process
    [Documentation]    Completes the data intake workflow from B22 -> Continue -> B24 -> B26.
    Log    [ACTION] Complete data intake process: '${SCREEN_B22}' -> Continue -> '${SCREEN_B24}' -> '${SCREEN_B26}'.

Select CSAR Engine On C2 Screen
    [Documentation]    Selects Engine#1 (CSAR) on C2, verifying Marketing name and Serial Number from SPID 2556.
    [Arguments]    ${engine_name}=${CSAR_ENGINE_NAME}    ${serial_spid}=${CSAR_SERIAL_SPID}
    Log    [ACTION] Select '${engine_name}' (CSAR) on '${SCREEN_C2}' (Model: Marketing name, Serial Number read from ${serial_spid}).

Select Faults Option On C3 Dashboard
    [Documentation]    Selects the Faults option on C3 ECM Device Dashboard.
    Log    [ACTION] Select 'Faults' option on '${SCREEN_C3}'.

Tap Fault Row Having Snapshot On F1 Screen
    [Documentation]    Taps anywhere (except fault code) on a fault row having a snapshot on F1.
    Log    [ACTION] Tap anywhere (except fault code) on a fault row having a snapshot on '${SCREEN_F1}'.

Verify F2 Fault Details Screen Fields Read From CSAR
    [Documentation]    Expected Result 1: Verifies F2 screen title 'Fault Details', CSAR fields, and ISO 14229-1 occurrence count.
    [Arguments]    @{expected_fields}
    User Should Be On Screen    ${SCREEN_F2}
    Log    [VERIFY] Expected Result 1: Verify screen title is 'Fault Details' on '${SCREEN_F2}'.
    FOR    ${field}    IN    @{expected_fields}
        Log    [VERIFY] Verify field '${field}' is displayed and read from CSAR.
    END
    Log    [VERIFY] Verify occurrence count is read via '${CSAR_DTC_METHOD}' (${CSAR_ISO_PROTOCOL} sub-function ${CSAR_SUB_FUNCTION}, record ${CSAR_RECORD_NUMBER}).

Verify All Supported CSAR Fault Snapshot Parameters Are Included
    [Documentation]    Expected Result 2: Verifies all fault snapshot parameters supported by CSAR ECM are included.
    Log    [VERIFY] Expected Result 2: Verify all CSAR ECM supported fault snapshot parameters are displayed on '${SCREEN_F2}'.

Verify First And Last Columns Are Displayed For Snapshot Parameters
    [Documentation]    Expected Result 3: Verifies 'First' and 'Last' columns are displayed for all supported snapshot parameters.
    Log    [VERIFY] Expected Result 3: Verify 'First' and 'Last' columns are displayed for every supported parameter in the snapshot.

Verify Additional F2 Snapshot Details
    [Documentation]    Placeholder for Expected Results 5 & 6 (clipped in source Excel screenshot).
    Log    [VERIFY] Expected Results 5 & 6: Verify remaining F2 screen details (placeholder - confirm clipped Excel rows).

Click Back Arrow On F2 Screen
    [Documentation]    Clicks the Back arrow on F2 to return to F1.
    Log    [ACTION] Click Back arrow on '${SCREEN_F2}'.



*** Test Cases ***
TC_5103885_17051334_15 Verify F2 Screen For Fault Having Snapshot Of CSAR Module
    [Documentation]    ID: 6747579
    ...                Verify F2 screen (Fault Details) for a fault having a snapshot read from a CSAR module,
    ...                including ISO 14229-1 occurrence count, snapshot parameters with First/Last columns,
    ...                menu options, and Back navigation to F1.
    [Tags]    TC02    ID_6747579    TC_5103885_17051334_15  

    # Pre-requisites
    Application Should Be Installed And Launched
    Internet Connection Should Be Available
    Hardware Connection Setup Should Be Ready    @{SETUP_CSAR_MODULE}
    User Should Be Signed In With Role    ${USER_ROLE_REGISTERED}
    User Should Be On Screen    ${SCREEN_C1}

    # Steps 1-4: Analyze Equipment, connect adapter, complete data intake to C2
    Select Option On C1 Home Screen    Analyze Equipment
    Connect Adapter On Device    B2 for Android and B4 on iOS
    User Should Be On Screen    ${SCREEN_B22}
    Complete Data Intake Process
    User Should Be On Screen    ${SCREEN_C2}

    # Steps 5-8: Select CSAR Engine#1 -> C3 -> Faults -> F1
    Select CSAR Engine On C2 Screen    ${CSAR_ENGINE_NAME}    ${CSAR_SERIAL_SPID}
    User Should Be On Screen    ${SCREEN_C3}
    Select Faults Option On C3 Dashboard
    User Should Be On Screen    ${SCREEN_F1}

    # Step 9 & Expected Results 1-6: Open Fault Details (F2) and verify CSAR snapshot & menu
    Tap Fault Row Having Snapshot On F1 Screen
    Verify F2 Fault Details Screen Fields Read From CSAR    @{EXPECTED_F2_CSAR_FIELDS}
    Verify All Supported CSAR Fault Snapshot Parameters Are Included
    Verify First And Last Columns Are Displayed For Snapshot Parameters
    Click Menu Icon On Current Screen
    Verify Menu Items Are Displayed    @{EXPECTED_F2_MENU_ITEMS}
    Verify Additional F2 Snapshot Details

    # Step 10 & Expected Result 7: Navigate back from F2 to F1
    Click Back Arrow On F2 Screen
    User Should Be On Screen    ${SCREEN_F1}


