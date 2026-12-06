
*** Settings ***
Library    ../Libraries/common.py
Library    SeleniumLibrary
Library    Collections

Suite Setup       Initialize Test Environment
Suite Teardown    Close All Browsers


*** Variables ***
${APP_URL}             https://marmelab.com/react-admin-demo/#/login
${SUCCESS_CREATE}      //div[text()="Customer created"]
${SUCCESS_UPDATE}      //div[contains(text(),"updated")]

@{CUSTOMER_LIST}
@{INVALID_RECORDS}


*** Test Cases ***

TASK-01 Create First Five Customers
    @{new_customers}    Get Slice From List    ${CUSTOMER_LIST}    0    5

    FOR    ${customer}    IN    @{new_customers}
        Go To Customer Section
        Start New Customer Entry
        Fill Customer Form
        ...    ${customer}[first_name]
        ...    ${customer}[last_name]
        ...    ${customer}[email]
        Save New Customer
    END


TASK-02 Update Existing Customer Information
    @{customers_to_update}    Get Slice From List    ${CUSTOMER_LIST}    5    10

    FOR    ${position}    ${customer}    IN ENUMERATE    @{customers_to_update}    start=6
        Go To Customer Section
        Select Customer Record    ${position}
        Edit Customer Information
        ...    ${customer}[first_name]
        ...    ${customer}[last_name]
        ...    ${customer}[email]
    END


TASK-03 Validate Customer Information
    ${index}    Set Variable    ${0}

    FOR    ${customer}    IN    @{CUSTOMER_LIST}
        ${index}    Evaluate    ${index} + 1
        Check Customer Information    ${index}    ${customer}
    END

    Should Be Empty    ${INVALID_RECORDS}
    ...    Customer information mismatch: ${INVALID_RECORDS}


TASK-04 Count Users With Orders
    Go To Customer Section

    ${users_to_check}    Set Variable    ${10}
    ${users_with_orders}    Set Variable    ${0}

    FOR    ${row_index}    IN RANGE    1    11
        ${customer_name}    Get Text
        ...    (//tbody/tr)[${row_index}]/td[2]

        ${order_text}    Get Text
        ...    (//tbody/tr)[${row_index}]/td[4]

        ${order_count}    Evaluate    int($order_text.strip() or 0)

        IF    ${order_count} > 0
            ${users_with_orders}    Evaluate
            ...    ${users_with_orders} + 1

            Log To Console
            ...    ${users_with_orders}. ${customer_name} - ${order_count} orders
        END
    END

    ${summary}    Set Variable
    ...    Users with orders: ${users_with_orders} out of ${users_to_check}

    ${separator}    Evaluate    "=" * len($summary)

    Log To Console    \n${separator}
    Log To Console    ${summary}
    Log To Console    ${separator}


*** Keywords ***

Initialize Test Environment
    ${customer_data}    Get Users
    Set Suite Variable    ${CUSTOMER_LIST}    ${customer_data}

    Open Browser    ${APP_URL}    chrome
    Maximize Browser Window

    Login To Application


Login To Application
    [Arguments]    ${username}=demo    ${password}=demo

    Wait Until Element Is Visible    //input[@name="username"]
    Input Text    //input[@name="username"]    ${username}

    Wait Until Element Is Visible    //input[@name="password"]
    Input Text    //input[@name="password"]    ${password}

    Click Button    //button[@type="submit"]

    Wait Until Element Is Visible    //p[text()="Dashboard"]
    Wait Until Element Is Visible    //*[contains(@class,"MuiSkeleton")]


Go To Customer Section
    Click Element    //a[p[text()="Customers"]]

    Wait Until Element Is Visible
    ...    //h6[descendant::span[text()="Customers"]]

    Wait Until Element Is Visible    //table
    Wait Until Element Is Visible    //tbody//tr

    ${search_available}    Run Keyword And Return Status
    ...    Element Should Be Visible    //input[@placeholder="Search"]

    IF    ${search_available}
        Reset Search Field    //input[@placeholder="Search"]
    END


Start New Customer Entry
    Click Element    //a[@aria-label="Create"]
    Wait Until Element Is Visible    //input[@name="first_name"]    15s


Fill Customer Form
    [Arguments]    ${first}    ${last}    ${email}

    Input Text    //input[@name="first_name"]    ${first}
    Input Text    //input[@name="last_name"]    ${last}
    Input Text    //input[@name="email"]    ${email}


Save New Customer
    Click Button    //button[@aria-label="Save"]

    Wait Until Element Is Visible    ${SUCCESS_CREATE}
    Wait Until Element Is Not Visible    ${SUCCESS_CREATE}    15s


Select Customer Record
    [Arguments]    ${position}

    Click Element    (//tbody//tr)[${position}]//td[2]

    Wait Until Element Is Visible    //input[@name="first_name"]


Select Customer By Name
    [Arguments]    ${customer_name}

    Find Customer Record    ${customer_name}

    Click Element
    ...    //tbody//tr[contains(normalize-space(.),"${customer_name}")]//td[2]

    Wait Until Element Is Visible    //input[@name="first_name"]


Find Customer Record
    [Arguments]    ${customer_name}

    Wait Until Element Is Visible    //input[@placeholder="Search"]

    Reset Search Field    //input[@placeholder="Search"]
    Input Text    //input[@placeholder="Search"]    ${customer_name}

    Wait Until Element Is Visible
    ...    //tbody//tr[contains(normalize-space(.),"${customer_name}")]
    ...    15s


Edit Customer Information
    [Arguments]    ${first}    ${last}    ${email}

    Reset Search Field    //input[@name="first_name"]
    Input Text    //input[@name="first_name"]    ${first}

    Reset Search Field    //input[@name="last_name"]
    Input Text    //input[@name="last_name"]    ${last}

    Reset Search Field    //input[@name="email"]
    Input Text    //input[@name="email"]    ${email}

    Click Button    //button[@aria-label="Save"]

    Wait Until Element Is Visible    ${SUCCESS_UPDATE}
    Wait Until Element Is Not Visible    ${SUCCESS_UPDATE}    15s


Check Customer Information
    [Arguments]    ${index}    ${customer}

    ${customer_name}    Set Variable
    ...    ${customer}[first_name] ${customer}[last_name]

    Go To Customer Section
    Select Customer By Name    ${customer_name}

    ${first_match}    Validate Customer Field
    ...    //input[@name="first_name"]    ${customer}[first_name]

    ${last_match}    Validate Customer Field
    ...    //input[@name="last_name"]    ${customer}[last_name]

    ${email_match}    Validate Customer Field
    ...    //input[@name="email"]    ${customer}[email]

    ${complete_name}    Evaluate    $first_match and $last_match

    ${name_status}    Set Variable If    ${complete_name}    OK    FAIL
    ${email_status}    Set Variable If    ${email_match}    OK    FAIL

    Log To Console    \n====== User ${index} ======
    Log To Console    Name: ${name_status}
    Log To Console    Email: ${email_status}

    IF    not ${complete_name} or not ${email_match}
        Append To List    ${INVALID_RECORDS}    ${customer_name}
    END


Validate Customer Field
    [Arguments]    ${field_locator}    ${expected_value}

    ${result}    Run Keyword And Return Status
    ...    Wait Until Keyword Succeeds    6x    500ms
    ...    Textfield Value Should Be    ${field_locator}    ${expected_value}

    RETURN    ${result}


Reset Search Field
    [Arguments]    ${locator}

    Press Keys    ${locator}    CTRL+a    BACKSPACE
