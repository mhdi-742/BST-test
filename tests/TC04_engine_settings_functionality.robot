*** Settings ***
Documentation       TC04 - Engine Settings functionality (H1 Features screen and H2 Parameters screen).

Resource            ../variables/common_variables.resource
Resource            ../resources/common_keywords.resource


*** Variables ***
${USER_ROLE_SRVX}               SRVx User
${SCREEN_H1}                    H1 - Engine Settings Features Screen
${SCREEN_H2}                    H2 - Engine Settings Feature Parameters Screen


*** Keywords ***
Select Engine And Navigate To ECM Device Dashboard
    [Documentation]    Selects the connected Engine on C2 and navigates to C3 ECM Device Dashboard.
    Log    [ACTION] Select Engine on '${SCREEN_C2}' and navigate to '${SCREEN_C3}'.

Select Engine Settings Row On ECM Device Dashboard
    [Documentation]    Selects the 'Engine Settings' row on C3 to navigate to H1.
    Log    [ACTION] Select 'Engine Settings' row on '${SCREEN_C3}'.

Verify H1 Screen Lists All Available Features With Values
    [Documentation]    Expected Result 1: Verifies navigation to H1 with all available features listed along with their values.
    User Should Be On Screen    ${SCREEN_H1}
    Log    [VERIFY] Expected Result 1: Verify all available Engine Settings features are listed with their current values on '${SCREEN_H1}'.

Expand Unlocked And Readable Feature On H1 Screen
    [Documentation]    Expands any feature on H1 that is neither write-blocked nor read-blocked.
    Log    [ACTION] Expand a feature on '${SCREEN_H1}' that is not write-blocked and not read-blocked.

Verify H2 Screen Displays Parameters Belonging To Selected Feature
    [Documentation]    Expected Result 2: Verifies navigation to H2 displaying parameters belonging to the selected feature.
    User Should Be On Screen    ${SCREEN_H2}
    Log    [VERIFY] Expected Result 2: Verify '${SCREEN_H2}' displays all corresponding parameters belonging to the selected feature.


*** Test Cases ***
TC_BuildStability Verify Engine Settings Functionality
    [Documentation]    TC_BuildStability : Verify Engine settings functionality.
    ...                Note: Applicable for all 5.2, 6.0, and higher builds.
    [Tags]    TC04    TC_BuildStability    Engine_Settings    H1    H2    SRVx

    # Pre-requisites
    Application Should Be Launched On Mobile Device
    Hardware Connection Setup Should Be Ready    @{SETUP_MOBILE_INLINE_ECM}
    User Should Be Signed In With Role    ${USER_ROLE_SRVX}
    User Should Be On Screen    ${SCREEN_C1}

    # Steps 1-6 & Expected Result 1: Navigate C1 -> C2 -> ECM Dashboard -> Engine Settings (H1)
    Select Option On C1 Home Screen    Analyze Equipment
    User Should Be On Screen    ${SCREEN_C2}
    Select Engine And Navigate To ECM Device Dashboard
    Select Engine Settings Row On ECM Device Dashboard
    Verify H1 Screen Lists All Available Features With Values

    # Steps 7-8 & Expected Result 2: Expand unlocked/readable feature and verify H2 parameters
    Expand Unlocked And Readable Feature On H1 Screen
    Verify H2 Screen Displays Parameters Belonging To Selected Feature


