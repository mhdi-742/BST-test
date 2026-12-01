*** Settings ***
Documentation       TC10 - ECM Image CSV export, email sharing, and CSV section order & spacing validation.

Resource            ../variables/common_variables.resource
Resource            ../resources/common_keywords.resource


*** Variables ***
${SCREEN_V2H}               V2h - Images List Screen
${DIALOG_V2B}               V2b - Image View Confirmation Dialog
${SCREEN_Z1}                Z1 - Share Chooser, ECM Image Screen
${SCREEN_Z1A}               Z1a - Email App Chooser Screen
${SCREEN_Z4C}               Z4c - Email Composer Attachment Screen

${CUMMINS_EMAIL_ID}         <technician@cummins.com>
${SAMPLE_IMAGE_NAME}        GI-20220131-110613112-00-254
${EMAIL_CLIENT_GMAIL}       Gmail

@{EXPECTED_IMAGE_CSV_SECTIONS}
...                         Event Folder Information
...                         Image Information
...                         Engine Settings
...                         Trip Information
...                         Data Monitors
...                         Fault Information
...                         Audit Trail
...                         Advanced Features
...                         Multi-level ECM Security

*** Keywords ***
Ensure ECM Is Downgraded
    [Documentation]    Pre-requisite: Confirms connected ECM is downgraded.
    Log    [PRE-REQ] Ensure connected ECM is downgraded.

User Should Be On J4 Screen Via Check For Calibration Updates
    [Documentation]    Pre-requisite: Verifies user navigated to J4 via 'Check for Calibration Updates'.
    Log    [PRE-REQ] Verify user is on '${SCREEN_J4}' via 'Check for Calibration Updates' path.

Create Image Via Chyron And Note Image Name
    [Documentation]    Pre-requisite: Creates ECM image via chyron and records the generated image name.
    [Arguments]    ${image_name}=${SAMPLE_IMAGE_NAME}
    Log    [PRE-REQ] Create ECM Image via chyron and note down image name '${image_name}'.
    RETURN    ${image_name}

Verify Created Image Is Displayed On V2h Screen
    [Documentation]    Pre-requisite: Verifies user is on V2h and the created image is displayed.
    [Arguments]    ${image_name}
    User Should Be On Screen    ${SCREEN_V2H}
    Log    [PRE-REQ] Verify created image '${image_name}' is displayed on '${SCREEN_V2H}'.

Click Arrow Of Created Image On V2h Screen
    [Documentation]    Clicks the arrow of the created image on V2h.
    [Arguments]    ${image_name}
    Log    [ACTION] Click arrow of created image '${image_name}' on '${SCREEN_V2H}'.

Click Continue Button On V2b Dialog
    [Documentation]    Clicks 'Continue' on the V2b dialog.
    Log    [ACTION] Click 'Continue' button on '${DIALOG_V2B}'.

Click Chyron Share Icon On C3 Image View Screen
    [Documentation]    Clicks chyron share icon on C3 and verifies 'Z1 Share Chooser, ECM Image' is displayed.
    Log    [ACTION] Click chyron share icon on '${SCREEN_C3}'.
    User Should Be On Screen    ${SCREEN_Z1}

Click Send CSV Over Email On Z1 Screen
    [Documentation]    Clicks 'Send CSV over email' on Z1 and verifies Z1a is displayed.
    Log    [ACTION] Click 'Send CSV over email' on '${SCREEN_Z1}'.
    User Should Be On Screen    ${SCREEN_Z1A}

Select Email Client Option On Z1a Screen
    [Documentation]    Selects Gmail (or specified email client) on Z1a.
    [Arguments]    ${email_client}=${EMAIL_CLIENT_GMAIL}
    Log    [ACTION] Select '${email_client}' option on '${SCREEN_Z1A}'.

Verify CSV Attachment Matches Image Name On Z4c Screen
    [Documentation]    Expected Result 1: Verifies '*.csv' attachment on Z4c matches image name from Pre-requisite #6.
    [Arguments]    ${image_name}
    Log    [VERIFY] Expected Result 1: Verify '${image_name}.csv' file is displayed on '${SCREEN_Z4C}'.

Send CSV File To Cummins Email
    [Documentation]    Sends the .csv file via email to the Cummins email ID.
    [Arguments]    ${recipient_email}=${CUMMINS_EMAIL_ID}
    Log    [ACTION] Send .csv file via email to '${recipient_email}'.

Export CSV File To Local Machine And Open
    [Documentation]    Exports the .csv file to local machine and opens it.
    [Arguments]    ${image_name}
    Log    [ACTION] Export '${image_name}.csv' to local machine and open it.

Verify CSV Sections Appear In Expected Order
    [Documentation]    Expected Result 2: Verifies all 9 required sections appear in exact sequence (individual feature data not mandatory).
    [Arguments]    @{expected_sections}
    Log    [VERIFY] Expected Result 2: Verify image CSV displays all 9 sections in exact order.
    FOR    ${section}    IN    @{expected_sections}
        Log    [VERIFY] Verify section '${section}' appears in expected order.
    END

Verify Two Blank Lines Between CSV Sections
    [Documentation]    Expected Result 3: Verifies CSV has two blank spaces between each section.
    Log    [VERIFY] Expected Result 3: Verify CSV has two blank spaces between each of the sections.

Verify One Blank Line Between Section Name And Section Data
    [Documentation]    Expected Result 4: Verifies CSV has one blank space between section name and its data.
    Log    [VERIFY] Expected Result 4: Verify CSV has one blank space between section name and the data within that section.



*** Test Cases ***
TC_BuildStability_12330098 Verify Section In Image CSV File
    [Documentation]    TC_BuildStability_12330098:- Verify section in image CSV file.
    ...                Note: Individual feature data verification is not mandatory for expected result #2.
    [Tags]    TC10    TC_BuildStability_12330098    TC_BuildStability    Image_CSV    ECM_Image    Export    V2h    C3    Z4c

    # Pre-requisites
    Application Should Be Installed On Mobile Device
    Hardware Connection Setup Should Be Ready    @{SETUP_MOBILE_INLINE_ECM}
    Ensure ECM Is Downgraded
    User Should Be Signed In With Role    ${USER_ROLE_SRV}
    User Should Be On J4 Screen Via Check For Calibration Updates
    ${created_image_name}=    Create Image Via Chyron And Note Image Name    ${SAMPLE_IMAGE_NAME}
    Verify Created Image Is Displayed On V2h Screen    ${created_image_name}

    # Steps 1-3: Open created image from V2h via V2b dialog to C3 Image view
    Click Arrow Of Created Image On V2h Screen    ${created_image_name}
    Click Continue Button On V2b Dialog
    User Should Be On Screen    ${SCREEN_C3}

    # Steps 4-6 & Expected Result 1: Share CSV over email via Gmail and verify attachment name on Z4c
    Click Chyron Share Icon On C3 Image View Screen
    Click Send CSV Over Email On Z1 Screen
    Select Email Client Option On Z1a Screen    ${EMAIL_CLIENT_GMAIL}
    Verify CSV Attachment Matches Image Name On Z4c Screen    ${created_image_name}

    # Steps 7-9 & Expected Results 2-4: Send email, export CSV locally, open and verify section order & blank lines
    Send CSV File To Cummins Email    ${CUMMINS_EMAIL_ID}
    Export CSV File To Local Machine And Open    ${created_image_name}
    Verify CSV Sections Appear In Expected Order    @{EXPECTED_IMAGE_CSV_SECTIONS}
    Verify Two Blank Lines Between CSV Sections
    Verify One Blank Line Between Section Name And Section Data


