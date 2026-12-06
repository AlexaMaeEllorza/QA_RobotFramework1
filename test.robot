*** Settings ***
Library    ../Libraries/Common.py
Library    SeleniumLibrary
Test Teardown    Capture Page Screenshot

# Test Setup    Capture Page Screenshot

Suite Setup    Suite Init

*** Variables ***

${app_url}    https://marmelab.com/react-admin-demo//#/login

*** Test Cases ***
Test-01


    Navigate to Customer Page

    Open Create Customer Modal

    Input User Details

    Submit Create Customer Modal

    Verify User Details
    
    Get Customer Row

*** Keywords ***

Suite Init

    Get Users
    
    Open Browser    ${app_url}    chrome    options=add_argument("--start-maximized")
    
    Login User


Login User

    [Arguments]     ${username}=demo    ${password}=demo
    
    Wait Until Element Is Visible    //input[@name="username"]
    Input Text    //input[@name="username"]    ${username}

    Wait Until Element Is Visible    //input[@name="password"]
    Input Text    //input[@name="password"]    ${password}

    Click Button    //button[@type="submit"]
    Sleep    7s
    
    Wait Until Element Is Visible    //p[text()="Dashboard"]
    Wait Until Element Is Not Visible    //*[contains(@class,"Muiskeleton")]

Navigate to Customer Page
    # (//p[text()="Customers"])[2]
    Click Element    //a[p[text()="Customers"]]

    Wait Until Element Is Visible    //h6[descendant::span[text()="Customers"]]

    Wait Until Element Is Visible    //table

    Wait Until Element Is Not Visible    //img[contains(@scr, "undefined")]

Open Create Customer Modal

    Click Element    //a[@aria-label="Create"]
    Wait Until Element Is Visible    //div[contains(@class, "create-page")]
    Wait Until Element Is Visible    //input[@name['first_name']]

Input User Details
    
    Wait Until Element Is Visible    //div[contains(@class, "create-page")]
    Wait Until Element Is Visible    //input[@name['first_name']]

    Input Text    //input[@name="first_name"]    text
    Input Text    //input[@name="last_name"]    text
    Input Text    //input[@name="email"]    text@email.com

Submit Create Customer Modal
    
    Click Button    //button[@aria-label="Save"]

    Wait Until Element Is Visible    //div[text()="Customer created"]

Verify User Details
    ${first_name}    Get Value    //input[@name="first_name"]
    ${last_name}    Get Value    //input[@name="last_name"]
    ${email}    Get Value    //input[@name="email"] 
    

    Should Be Equal As Strings    ${first_name}    text
    Should Be Equal As Strings    ${last_name}    text
    Should Be Equal As Strings    ${email}     text@email.com

Verify User Row Is Visible
    ${user_row}    Get Customer Row
    Run Keyword If  not $user_row
    ...    Fail    Row Not Found.

Get Customer Row
    Navigate to Customer Page

    ${web_elems}    Get WebElements    //tbody//tr

    FOR    ${i}  ${elem}  IN ENUMERATE    @{web_elems}
        ${name}     Get Text    ((//tbody//tr)[${i+1}]//td)[2]
        ${name}    Clean Text    ${name}
        Return From Keyword If    "text text"=="${name}"    ${elem}
    END
    RETURN    None

Clean Text
    [Arguments]    ${text}
    IF   "\\n" in $text
        ${text}    Evaluate    $text.replace("\\n", "")[1:]     
    END
    Return From Keyword    ${text}

Clear Then Input Text
    [Arguments]    ${locator}    ${text}
    Press Keys    ${locator}    CTRL+a    BACKSPACE
    Input Text    ${locator}    ${text}