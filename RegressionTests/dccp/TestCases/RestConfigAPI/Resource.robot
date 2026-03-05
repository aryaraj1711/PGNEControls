*** Settings ***
Library                 Collections
Library                ../../../Libs/RestAPIConfig.py
Library                 JSONLibrary
Resource                ../../GlobalResources/Resource.robot

*** Keywords ***
Clear UserConfiguration Data
    Open Connection And Log In    ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ${rc}=    Execute Command    rm -f '/home/${USERNAME}/SYNCConnect/lite/out/UserConfig.xml'     sudo=True      sudo_password=${PASSWORD}      return_rc=True
    ${rc}=    Execute Command    rm -f '/home/${USERNAME}/SYNCConnect/lite/out/UserConfigBundle.tar.gz'     sudo=True      sudo_password=${PASSWORD}      return_rc=True