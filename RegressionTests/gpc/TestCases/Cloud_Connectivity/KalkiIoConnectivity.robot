*** Settings ***
Library        Rammbock
Suite Setup    Run Keywords    Define KIO protocol
...    AND     Start Client    id1    7777
...    AND     Start Client    id2    8888
...    AND     Start Client    id3    9999

*** Variables ***


*** Test Cases ***
Command ID 1
    Message for Command ID 1
    Client Sends Message    name=id1    value:Hello World!
    Message for Command ID 1
    ${msg}=     Client Receives Message    name=id1
    Log    ${msg.value.chars}
    Should Be Equal As Strings    Hello World!    ${msg.value.chars}

Command ID 2
    Message for Command ID 2
    Client Sends Message    name=id2
    ${msg}=     Client Receives without validation     name=id2
    Log    ${msg.value.chars}



*** Keywords ***
# START(1B),RESERVE(2B),LEN(2B),VAR_DATA(LENB)

Define KIO protocol
    New Protocol    KIO
    u8     start        0x26
    u16    reserved     0x00
    u16    messageLength
    Pdu    messageLength
    End Protocol

Message for Command ID 1
    New Message      id_1_msg    protocol=KIO
    u8     opt_hdr       0x0a
    u8     ctrl_byte     0
    u16    cmd_id        1
    chars    *    value

Message for Command ID 2
    New Message      id_1_msg    protocol=KIO
    u8     opt_hdr       0x0a
    u8     ctrl_byte     0
    u16    cmd_id        1
    chars    *    value

Message for Command ID 3
    New Message      id_1_msg    protocol=KIO
    u8     opt_hdr       0x0a
    u8     ctrl_byte     0
    u16    cmd_id        1
    chars    *    value

Receive Message
    Define command message
    ${msg}=     Client Receives message
    Log to console     ${msg.value.chars}
    [Return]    ${msg.value.chars}

Send Message from client
    [Arguments]    ${client_id}    ${msgstring}
    Define command message
    Client Sends Message    name=${client_id}    value:${msgstring}

Start Client
    [Arguments]    ${client_id}    ${port}
    Start Tcp Client    name=${client_id}    protocol=KIO
    Connect    192.168.100.202    ${port}    name=${client_id}
