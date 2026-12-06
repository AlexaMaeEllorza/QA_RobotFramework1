*** Settings ***
Library    SeleniumLibrary
Library    Collections

*** Variables ***
${variable_1}    1
${variable_2}    3
@{list_1}   a   b   c
&{dict_1}    key_1=value_1    key_2=value_2

*** Test Cases ***
TEST-01
    Log To Console    \n
    # ${sum}    Evaluate    ${variable_1} + ${variable_2}
    # Log To Console    Addition: ${sum}
    # Log    ${sum}
        
    # ${diff}    Evaluate    ${variable_1} - ${variable_2}
    # Log To Console    Subtraction: ${diff}
    # Log    ${diff}

    # ${product}    Evaluate    ${variable_1} * ${variable_2}
    # Log To Console    Multiplication: ${product}
    # Log    ${product}

    # ${ans}    Evaluate    ${variable_1} / ${variable_2}
    # Log To Console    Division: ${ans}
    # Log    ${ans}

    # ${ans}    Get Sum    ${variable_1}    ${variable_2}
    # Log To Console    ${ans}
    # # Log    ${ans} 

    # Log To Console    ${list_1}[0]
    
    # Log To Console    Initial: ${list_1}
    # Append To List    ${list_1}    d
    # Log To Console    Appended: ${list_1}

    # Log To Console    ${dict_1}
    # Log To Console    ${dict_1['key_1']}
    # Log To Console    ${dict_1}[key_2]
    
    # Set To Dictionary    ${dict_1}    key_3=value_3
    # Log To Console    ${dict_1}

    # FOR    ${element}    IN    @{list_1}
    #     Log To Console    ${element}   
    # END

    # FOR    ${element}    IN    ${list_1}
    #     Log To Console    ${element}   
    # END
    
    # ${variable_1}    Set Variable    2

    ${ans}    Evaluate    ${variable_1} + ${variable_2}
    ${reminder}    Get Reminder    ${ans}
    Log To Console    ${reminder}

    IF    ${reminder} == 0
        Pass Execution    ${ans} is even
    ELSE
        Fail    ${ans} is odd
    END
    
    Should Be Equal As Integers    ${reminder}    0    ${ans} is not even. reminder is ${reminder}
    
    # Pass Execution    ${ans} is even.
    # Fail    ${ans} is odd.

TEST-02
    Open Browser    https://www.google.com  chrome    options=add_argument("--start-maximized")
    # Input Text    //textarea[@aria-label="Search"]    sample

    # Input Text    name:q   sample
    Press Keys    name:q   sample    ENTER

    Sleep    5s
    # Click Element
    

*** Keywords ***
 
Get Sum
    [Arguments]    ${var_1}    ${var_2}
    ${ans}    Evaluate    ${var_1} + ${var_2}
    RETURN    ${ans}

Get Reminder
    [Arguments]    ${var_1}
    ${result}    Evaluate    ${var_1} % 2
    RETURN    ${result}