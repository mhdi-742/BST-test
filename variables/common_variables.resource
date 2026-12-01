*** Variables ***
# Common Application & Environment Variables (Shared Across Test Cases)
${APP_NAME}                             Guidanz Diagnostic Toolkit
${USER_PIN}                             258963

# Common User Roles
${USER_ROLE_LOGGED_IN}                  Logged-in User
${USER_ROLE_REGISTERED}                 Registered User
${USER_ROLE_SRV}                        SRV User

# Common Hardware Setups (Lists)
@{SETUP_CONTROLLER_POWER}
...                                     Controller
...                                     Device
...                                     Power Supply

@{SETUP_MOBILE_INLINE_ECM}
...                                     Mobile Device
...                                     Inline 7/Inline Mini Adapter
...                                     Harness
...                                     Power Supply
...                                     ECM Module

# Common Screen Identifiers (Used Across Multiple Test Cases)
${SCREEN_C1}                            C1 - Home Screen
${SCREEN_C2}                            C2 - Equipment Summary Screen
${SCREEN_C3}                            C3 - ECM Device Dashboard / Image View Screen
${SCREEN_B22}                           B22 - Data Intake Screen
${SCREEN_F1}                            F1 - Faults Screen
${SCREEN_J4}                            J4 - Calibration Updates Screen
