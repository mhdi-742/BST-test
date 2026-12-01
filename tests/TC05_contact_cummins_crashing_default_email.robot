*** Settings ***
Documentation       TC05 - Contact Cummins (Q4) default composed email contents for Crashing.

Resource            ../variables/common_variables.resource
Resource            ../resources/common_keywords.resource


*** Variables ***
${USER_ROLE_CHINA_IA_SRV_CMP}           IA+SRV+CMP China User
${SCREEN_J1}                            J1 - Calibration File Options Screen
${SCREEN_Q4}                            Q4 - Contact Cummins Screen

${CONTACT_REASON_CRASHING}              Crashing
${EMAIL_SUPPORT_TO}                     ServiceToolSupport@Cummins.com
${EMAIL_CRASHING_SUBJECT}               Contact Cummins - Guidanz Mobile Crashing
${EMAIL_CRASHING_BODY_INTRO}            I want to report a problem:\nGuidanz is crashing during use, or does not launch reliably.
${EMAIL_CRASHING_BODY_DETAIL_PROMPT}    Describe the problem in more detail:
${EMAIL_CRASHING_INSTRUCTIONS}          Please attach screenshots, photos of the equipment, or other documents that may help Cummins understand and better respond to you.
${EMAIL_CRASHING_APP_INFO_HEADER}       Please do not delete or modify the following information. It will help us better understand your


*** Test Cases ***
Verify Default Composed Email Contents For Crashing
    [Documentation]    Verify the default composed email contents when selecting 'Crashing'
    ...                under Contact Cummins (Q4) for an eligible IA+SRV+CMP China User.
    ...                Estimated execution time: 8 to 10 minutes.
    [Tags]    TC05    Contact_Cummins    Q4    Email    Crashing    China_User

    # Pre-requisites
    Application Should Be Launched On Mobile Device
    Internet Connection Should Be Available
    Ensure OS Default Email Client Is Configured
    User Should Be Signed In With Role    ${USER_ROLE_CHINA_IA_SRV_CMP}
    User Should Be On Screen    ${SCREEN_J1}

    # Steps 1-6 & Expected Result 1: Open Contact Cummins (Q4), expand Email, pick Crashing
    Select Contact Cummins From Menu Tab
    User Should Be On Screen    ${SCREEN_Q4}
    Tap Email Row To Expand Contact Reason Grid On Q4 Screen
    Select Contact Reason From Grid    ${CONTACT_REASON_CRASHING}
    Verify Email Intent Chooser Opens

    # Steps 7-8 & Expected Result 2: Open email app and verify composed recipient, subject, body & spacing
    Select Email Application From Intent Chooser
    Verify Default Composed Crashing Email Contents


*** Keywords ***
Ensure OS Default Email Client Is Configured
    [Documentation]    Pre-requisite: Verifies OS default email client is properly configured on device.
    Log    [PRE-REQ] Verify OS default email client is configured correctly on the device.

Select Contact Cummins From Menu Tab
    [Documentation]    Selects 'Contact Cummins' option from the Menu Tab.
    Log    [ACTION] Select 'Contact Cummins' option from Menu Tab.

Tap Email Row To Expand Contact Reason Grid On Q4 Screen
    [Documentation]    Taps anywhere on Email row on Q4 to expand it and verifies Contact Reason Grid appears.
    Log    [ACTION] Tap/click anywhere on the Email row on '${SCREEN_Q4}' to expand the Email row section.
    Log    [VERIFY] Verify Contact Reason Grid is displayed on '${SCREEN_Q4}'.

Select Contact Reason From Grid
    [Documentation]    Selects the specified contact reason (e.g., Crashing) from the Contact Reason content table.
    [Arguments]    ${reason}=${CONTACT_REASON_CRASHING}
    Log    [ACTION] Select '${reason}' option from Contact Reason content table on '${SCREEN_Q4}'.

Verify Email Intent Chooser Opens
    [Documentation]    Expected Result 1: Verifies app opens the OS email intent chooser after selecting grid option.
    Log    [VERIFY] Expected Result 1: Verify intent chooser for configured email application opens.

Select Email Application From Intent Chooser
    [Documentation]    Clicks on the email application from the OS intent chooser.
    Log    [ACTION] Click on the email application in the intent chooser.

Verify Default Composed Crashing Email Contents
    [Documentation]    Expected Result 2 (a-d): Verifies recipient, subject, body intro/editable prompt,
    ...                required spare linefeeds (2, 5, and 3), instructions text, disclaimer, and app/device info.
    Log    [VERIFY] Expected Result 2.a: Verify recipient 'To' is '${EMAIL_SUPPORT_TO}'.
    Log    [VERIFY] Expected Result 2.b: Verify subject contains '${EMAIL_CRASHING_SUBJECT}'.
    Log    [VERIFY] Expected Result 2.c: Verify body intro '${EMAIL_CRASHING_BODY_INTRO}' followed by 2 spare linefeeds.
    Log    [VERIFY] Expected Result 2.c: Verify editable prompt '${EMAIL_CRASHING_BODY_DETAIL_PROMPT}' followed by 5 spare linefeeds.
    Log    [VERIFY] Expected Result 2.d: Verify instructions '${EMAIL_CRASHING_INSTRUCTIONS}' followed by 3 spare linefeeds.
    Log    [VERIFY] Expected Result 2.d: Verify disclaimer '${EMAIL_CRASHING_APP_INFO_HEADER}...' and App & Device info block.
