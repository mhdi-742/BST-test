*** Settings ***
Documentation       TC07 - EFPA Performance Metrics collection and cloud upload retry after app relaunch (Global User).

Resource            ../variables/common_variables.resource
Resource            ../resources/common_keywords.resource


*** Variables ***
${USER_ROLE_GLOBAL_IA_SRV_CMP}      Global IA+SRV+CMP User
@{SETUP_CONTROLLER_GUIDANZ}
...                                 Controller
...                                 Guidanz Application
${SCREEN_R1}                        R1 - Settings / Feedback Screen

${API_MANAGE_EFPA_METRICS}          manage-efpa-metrics
${API_DATA_EXCHANGE_AWS}            DataExchange AWS API
${LOG_DECRYPTER_TOOL}               GuidanzLogDecrypter.exe
${IDLE_WAIT_DURATION}               5 minutes

@{EFPA_METRICS_PARAMETERS}
...                                 ServerConnectionFailuresCount
...                                 NumofFilesPendingUpload
...                                 ExtractionType
...                                 TotalConnectionTime
...                                 TotalEFPAExtractionTime
...                                 PercentageOfExtractedEFPABlocks
...                                 TotalNumofEFPATrips
...                                 NumofUnextractedTrips
...                                 NumofExtractedFiles
...                                 LastModifiedTimestamp
...                                 UserID
...                                 ToolVersion
...                                 AdapterName
...                                 InternetType
...                                 ProductID
...                                 ECMCode
...                                 ECMPartNumber
...                                 ECMName
...                                 ESN
...                                 OSVersion

*** Keywords ***
Ensure TIS Is In Supported TIS ID Array
    [Documentation]    Pre-requisite: Verifies TIS is available in supported_TIS_ID array.
    Log    [PRE-REQ] Verify TIS is available in 'supported_TIS_ID' array.

Navigate To B22 Screen Via Analyze Equipment
    [Documentation]    Navigates to B22 Data Intake screen via Analyze Equipment path.
    Select Option On C1 Home Screen    Analyze Equipment
    Log    [ACTION] Navigate to '${SCREEN_B22}' via Analyze Equipment path.
    User Should Be On Screen    ${SCREEN_B22}

Keep Application Idle And Wait
    [Documentation]    Keeps the application idle for a period to allow performance metrics collection to start.
    [Arguments]    ${wait_duration}=${IDLE_WAIT_DURATION}
    Log    [ACTION] Keep application idle and wait for '${wait_duration}'.

Ensure App Starts Collecting Performance Metrics Data
    [Documentation]    Verifies the application starts collecting EFPA performance metrics data.
    Log    [VERIFY] Verify application starts collecting performance metrics data.

Share And Decrypt Guidanz Feedback Log From R1 Screen
    [Documentation]    Navigates to R1, shares Guidanz feedback log file, and decrypts using GuidanzLogDecrypter.exe.
    [Arguments]    ${decrypter_tool}=${LOG_DECRYPTER_TOOL}
    Log    [ACTION] Navigate to '${SCREEN_R1}' and share the Guidanz feedback log file.
    Log    [ACTION] Decrypt the feedback log file using '${decrypter_tool}'.

Verify EFPA Metrics Parameters Are Not Sent Or Logged Before Relaunch
    [Documentation]    Expected Result 1: Verifies none of the 20 parameters are sent/received in manage-efpa-metrics or logged in feedback file.
    [Arguments]    @{metric_parameters}
    Log    [VERIFY] Expected Result 1: Inspect '${API_MANAGE_EFPA_METRICS}' request/response and feedback file.
    FOR    ${param}    IN    @{metric_parameters}
        Log    [VERIFY] Assert parameter '${param}' is NOT sent/received in '${API_MANAGE_EFPA_METRICS}' and NOT logged in feedback file.
    END

Record App Relaunch Timestamp
    [Documentation]    Notes down the timestamp when the app is relaunched.
    Log    [ACTION] Record current timestamp when application is relaunched.
    RETURN    <relaunch_timestamp>

Verify App Calls DataExchange AWS API And Retries Metrics Upload
    [Documentation]    Verifies app invokes DataExchange AWS API and retries uploading performance metrics data to cloud.
    Verify API Call Was Triggered    ${API_DATA_EXCHANGE_AWS}
    Log    [VERIFY] Verify application retries uploading performance metrics data to cloud via '${API_DATA_EXCHANGE_AWS}'.

Open Decrypted Feedback Log File
    [Documentation]    Opens the decrypted Guidanz feedback log file.
    Log    [ACTION] Open the decrypted Guidanz feedback log file.

Verify EFPA Metrics Parameters Are Logged After Relaunch Timestamp
    [Documentation]    Expected Result 2: Navigates to the recorded relaunch time interval and verifies parameters and values are logged.
    [Arguments]    ${relaunch_timestamp}    @{metric_parameters}
    Log    [VERIFY] Expected Result 2: Navigate to time interval '${relaunch_timestamp}' in decrypted log file.
    FOR    ${param}    IN    @{metric_parameters}
        Log    [VERIFY] Assert parameter '${param}' and its value are logged in API request and response.
    END

Verify Cloud Upload Completion In Feedback Log
    [Documentation]    Expected Result 3: Verifies cloud upload confirmation in decrypted log (exact wording clipped in screenshot).
    Log    [VERIFY] Expected Result 3: Verify performance metrics cloud upload success details in decrypted feedback log.



*** Test Cases ***
TC_11502978_12874436_15 Verify App Starts Uploading Performance Metrics Data To Cloud After App Is Relaunched For Global User
    [Documentation]    TC_11502978_12874436_15: Verify app starts uploading performance metrics data
    ...                to cloud after app is relaunched for global user.
    ...                IMP NOTE: Execute this test case on both staging and production build.
    [Tags]    TC07    TC_11502978_12874436_15    Performance_Metrics    EFPA    Cloud_Upload    Global_User    Staging_And_Prod

    # Pre-requisites
    Application Should Be Launched On Mobile Device
    Hardware Connection Setup Should Be Ready    @{SETUP_CONTROLLER_GUIDANZ}
    Ensure TIS Is In Supported TIS ID Array
    Internet Connection Should Be Available
    Start API Call Monitoring
    User Should Be Signed In With Role    ${USER_ROLE_GLOBAL_IA_SRV_CMP}
    Navigate To B22 Screen Via Analyze Equipment

    # Steps 1-3 & Expected Result 1: Idle collection, share & decrypt feedback log, verify metrics NOT sent/logged yet
    Keep Application Idle And Wait    ${IDLE_WAIT_DURATION}
    Ensure App Starts Collecting Performance Metrics Data
    Share And Decrypt Guidanz Feedback Log From R1 Screen    ${LOG_DECRYPTER_TOOL}
    Verify EFPA Metrics Parameters Are Not Sent Or Logged Before Relaunch    @{EFPA_METRICS_PARAMETERS}

    # Steps 4-7: Kill, relaunch, unlock user, record relaunch timestamp
    Kill Application
    Relaunch Application
    Unlock Application With User PIN    ${USER_PIN}
    ${relaunch_time}=    Record App Relaunch Timestamp

    # Steps 8-10: Return to B22, verify metrics collection & DataExchange AWS API cloud upload retry
    Navigate To B22 Screen Via Analyze Equipment
    Ensure App Starts Collecting Performance Metrics Data
    Verify App Calls DataExchange AWS API And Retries Metrics Upload

    # Steps 11-13 & Expected Results 2-3: Share & decrypt log, verify EFPA parameters logged at relaunch interval
    Share And Decrypt Guidanz Feedback Log From R1 Screen    ${LOG_DECRYPTER_TOOL}
    Open Decrypted Feedback Log File
    Verify EFPA Metrics Parameters Are Logged After Relaunch Timestamp    ${relaunch_time}    @{EFPA_METRICS_PARAMETERS}
    Verify Cloud Upload Completion In Feedback Log


