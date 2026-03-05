*** Settings ***
Library    SSHLibrary
Library    Remote    http://${ADDRESS}:${PORT}
    

*** Variables ***
${HOST}                192.168.100.77
${USERNAME}            root
${PASSWORD}            Root123@#
${ADDRESS}    		   192.168.100.179
${PORT}       		   2054

*** Keywords ***
Launch AutoIt Script
	[Arguments] 	${ScriptName}
	StartAutoITScript		${ScriptName}