*** Settings ***
Library                 ../../Libs/Custom_Requests.py

*** Keywords ***
get
    [Arguments]    ${Base_URL}    ${uri}    ${headers}=${None}    ${body}=${None}    ${params}=${None}    ${expected_RC}=${200}
    &{headers}=    Run Keyword If    ${headers} is ${None}    Create Dictionary    Content-Type=application/json
    ${response}=    Get From Url    ${Base_URL}    ${uri}    data=${body}    headers=${headers}    params=${params}
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${expected_RC}
    [Return]    ${response.content}

post
    [Arguments]    ${Base_URL}    ${uri}    ${headers}=${None}    ${body}=${None}    ${params}=${None}    ${json_body}=${None}    ${expected_RC}=${200}    ${timeout}=${None}
    &{headers}=    Run Keyword If    ${headers} is ${None}    Create Dictionary    Content-Type=application/json
    ${response}=    Post To Url    ${Base_URL}    ${uri}    json=${json_body}    data=${body}    headers=${headers}    params=${params}        
    Log    ${response.status_code}
    Log    ${response.content}
    Should Be Equal As Numbers    ${response.status_code}    ${expected_RC}
    [Return]    ${response.content}
