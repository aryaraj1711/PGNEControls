*** Settings ***
Resource                ../../GlobalResources/Resource.robot
Resource                ../../../fs/GlobalResources/Resource.robot
Resource                Resource.robot
Library                 MQTTLibrary
Library                 Collections


Suite Setup       Run Keywords     Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
...    AND        Install and License SyncConnect
...    AND        Check whether Firmware is running
...    AND        Pull and tag docker image from repo    ${Modbus_sim}
...    AND        Pull and tag docker image from repo    ${CommandTestSimDockImgeNme}
...    AND        Clear Asan Logs

Suite Teardown    Close all connections

*** Variables ***
${modbus_configuration}                                                                     ${Modbus_Simulator_Dir}/conf/reg_config.json
${modbus_configuration_zeros}                                                               ${Modbus_Simulator_Dir}/conf/reg_config_zeros.json
${modbus_configuration_diag}                                                                ${Modbus_Simulator_Dir}/conf/reg_config_diag.json
${config_SingleIndication-ReadCoilStatus}                                                   ${ModbusFilesDir}/modbus_SingleIndication-ReadCoilStatus.xml
${config_SingleIndication-ReadDiscreteInput}                                                ${ModbusFilesDir}/modbus_SingleIndication-ReadDiscreteInput.xml
${config_SingleIndication-ReadHoldingRegister-SingleRegistertobeMappedtoSI}                 ${ModbusFilesDir}/modbus_SingleIndication-ReadHoldingRegister-SingleRegistertobeMappedtoSI.xml
${config_SingleIndication-ReadInputRegister-SingleRegistertobeMappedtoSI}                   ${ModbusFilesDir}/modbus_SingleIndication-ReadInputRegister-SingleRegistertobeMappedtoSI.xml
${config_DoubleIndication-ReadCoilStatus}                                                   ${ModbusFilesDir}/modbus_DoubleIndication-ReadCoilStatus.xml
${config_DoubleIndication-ReadDiscreteInput}                                                ${ModbusFilesDir}/modbus_DoubleIndication-ReadDiscreteInput.xml
${config_AnalogInput-ReadHoldingRegister}                                                   ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister.xml
${config_AnalogInput-ReadHoldingRegister-Double}                                            ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Double.xml
${config_AnalogInput-ReadHoldingRegister-Float}                                             ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Float.xml
${config_AnalogInput-ReadHoldingRegister-Float-lsw-msw}                                     ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Float(lsw-msw).xml
${config_AnalogInput-ReadHoldingRegister-Signed32bit-lsw-msw}                               ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Signed32bit(lsw-msw).xml
${config_AnalogInput-ReadHoldingRegister-Signed32bit-msw-lsw}                               ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Signed32bit(msw-lsw).xml
${config_AnalogInput-ReadHoldingRegister-SignedSingleRegister}                              ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-SignedSingleRegister.xml
${config_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister}                            ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister.xml
${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-lsw-msw}                             ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Unsigned32bit(lsw-msw).xml
${config_AnalogInput-ReadInputRegister}                                                     ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister.xml
${config_modbus_AnalogInput-ReadInputRegister-Float}                                        ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Float.xml
${config_modbus_AnalogInput-ReadInputRegister-Float-lsw-msw}                                ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Float(lsw-msw).xml
${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-lsw-msw}                          ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Signed32bit(lsw-msw).xml
${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-msw-lsw}                          ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Signed32bit(msw-lsw).xml
${config_modbus_AnalogInput-ReadInputRegister-SignedSingleRegister}                         ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-SignedSingleRegister.xml
${config_modbus_AnalogInput-ReadInputRegister-Unsigned32bit-lsw-msw}                        ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Unsigned32bit(lsw-msw).xml
${config_modbus_AnalogInput-ReadInputRegister-UnsignedSingleRegister}                       ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-UnsignedSingleRegister.xml
${config_PulseCounters-ReadHoldingRegister}                                                 ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister.xml
${config_PulseCounters-ReadHoldingRegister-Signed32bit-lsw-msw}                             ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Signed32bit(lsw-msw).xml
${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-lsw-msw}                           ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Unsigned32bit(lsw-msw).xml
${config_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister}                          ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister.xml
${config_PulseCounters-ReadHoldingRegister-SignedSingleRegister}                            ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-SignedSingleRegister.xml
${config_PulseCounters-ReadHoldingRegister-Signed32bit-msw-lsw}                             ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Signed32bit(msw-lsw).xml
${config_modbus_SingleCommand-ForceSingleCoil}                                              ${ModbusFilesDir}/modbus_SingleCommand-ForceSingleCoil.xml
${config_modbus_DoubleCommand-ForceMultipleCoils}                                           ${ModbusFilesDir}/modbus_DoubleCommand-ForceMultipleCoils.xml
${config_modbus_SingleCommand-ForceSingleRegister-RegisterMappedto16SingleCommands}         ${ModbusFilesDir}/modbus_SingleCommand-ForceSingleRegister-RegisterMappedto16SingleCommands.xml
${config_AnalogOutputs-ForceSingleRegister-SignedSingleRegister}                            ${ModbusFilesDir}/modbus_AnalogOutputs-ForceSingleRegister-SignedSingleRegister.xml
${config_AnalogOutputs-ForceSingleRegister-UnsignedSingleRegister}                          ${ModbusFilesDir}/modbus_AnalogOutputs-ForceSingleRegister-UnsignedSingleRegister.xml
${config_AnalogOutputs-ForceMultipleRegister-Float}                                         ${ModbusFilesDir}/modbus_AnalogOutputs-ForceMultipleRegister-Float.xml
${config_AnalogOutputs-ForceMultipleRegister-Float-lsw-msw}                                 ${ModbusFilesDir}/modbus_AnalogOutputs-ForceMultipleRegister-Float(lsw-msw).xml
${config_AnalogOutputs-ForceMultipleRegister-Signed32bit-lsw-msw}                           ${ModbusFilesDir}/modbus_AnalogOutputs-ForceMultipleRegister-Signed32bit(lsw-msw).xml
${config_AnalogOutputs-ForceMultipleRegister-Signed32bit-msw-lsw}                           ${ModbusFilesDir}/modbus_AnalogOutputs-ForceMultipleRegister-Signed32bit(msw-lsw).xml
${config_AnalogOutputs-ForceMultipleRegister-Unsigned32bit-lsw-msw}                         ${ModbusFilesDir}/modbus_AnalogOutputs-ForceMultipleRegister-Unsigned32bit(lsw-msw).xml
${config_CommunicationBreak1}                                                               ${ModbusFilesDir}/modbus_CommunicationBreak1.xml
${config_DiagnosticPoint1}                                                                  ${ModbusFilesDir}/modbus_DiagnosticPoint1.xml
${config_transactionId}                                                                     ${ModbusFilesDir}/modbus_transactionid.xml

${config_modbusTcp_Ieee20305_CommandTest}                                                   ${ModbusFilesDir}/modbusTcp_Ieee20305_CommandTest.xml
${ieee20305_srv_modbusTcp_Ieee20305_CommandTest}                                            ${serverdbDir}/2030_5_srv_modbusTcpMasterCommandTest.xml

#########################################Scale 0.1 cases ##############################################################################################################################
${config_AnalogInput-ReadHoldingRegister-Double_scale_0.1}                                            ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Double_scale(0.1).xml
${config_AnalogInput-ReadHoldingRegister-Float_scale_0.1}                                             ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Float_scale(0.1).xml
${config_AnalogInput-ReadHoldingRegister-Float-lsw-msw_scale_0.1}                                     ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Float(lsw-msw)_scale(0.1).xml
${config_AnalogInput-ReadHoldingRegister-Signed32bit-lsw-msw_scale_0.1}                               ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Signed32bit(lsw-msw)_scale(0.1).xml
${config_AnalogInput-ReadHoldingRegister-Signed32bit-msw-lsw_scale_0.1}                               ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Signed32bit(msw-lsw)_scale(0.1).xml
${config_AnalogInput-ReadHoldingRegister-SignedSingleRegister_scale_0.1}                              ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-SignedSingleRegister_scale(0.1).xml
${config_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister_scale_0.1}                            ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister_scale(0.1).xml
${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-lsw-msw_scale_0.1}                             ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Unsigned32bit(lsw-msw)_scale(0.1).xml
${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-msw-lsw_scale_0.1}                             ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Unsigned32bit(msw-lsw)_scale(0.1).xml

${config_modbus_AnalogInput-ReadInputRegister-Float_scale_0.1}                                        ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Float_scale(0.1).xml
${config_modbus_AnalogInput-ReadInputRegister-Float-lsw-msw_scale_0.1}                                ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Float(lsw-msw)_scale(0.1).xml
${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-lsw-msw_scale_0.1}                          ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Signed32bit(lsw-msw)_scale(0.1).xml
${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-msw-lsw_scale_0.1}                          ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Signed32bit(msw-lsw)_scale(0.1).xml
${config_modbus_AnalogInput-ReadInputRegister-SignedSingleRegister_scale_0.1}                         ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-SignedSingleRegister_scale(0.1).xml
${config_modbus_AnalogInput-ReadInputRegister-Unsigned32bit-lsw-msw_scale_0.1}                        ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Unsigned32bit(lsw-msw)_scale(0.1).xml
${config_modbus_AnalogInput-ReadInputRegister-UnsignedSingleRegister_scale_0.1}                       ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-UnsignedSingleRegister_scale(0.1).xml
${config_modbus_AnalogInput-ReadInputRegister-Unsigned32bit-msw-lsw_scale_0.1}                        ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Unsigned32bit(msw-lsw)_scale(0.1).xml

${config_PulseCounters-ReadHoldingRegister-Signed32bit-lsw-msw_scale_0.1}                             ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Signed32bit(lsw-msw)_scale(0.1).xml
${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-lsw-msw_scale_0.1}                           ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Unsigned32bit(lsw-msw)_scale(0.1).xml
${config_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister_scale_0.1}                          ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister_scale(0.1).xml
${config_PulseCounters-ReadHoldingRegister-SignedSingleRegister_scale_0.1}                            ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-SignedSingleRegister_scale(0.1).xml
${config_PulseCounters-ReadHoldingRegister-Signed32bit-msw-lsw_scale_0.1}                             ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Signed32bit(msw-lsw)_scale(0.1).xml
${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-msw-lsw_scale_0.1}                           ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Unsigned32bit(msw-lsw)_scale(0.1).xml
#########################################Scale 0.5 cases ##############################################################################################################################

${config_AnalogInput-ReadHoldingRegister-Double_scale_0.5}                                            ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Double_scale(0.5).xml
${config_AnalogInput-ReadHoldingRegister-Float_scale_0.5}                                             ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Float_scale(0.5).xml
${config_AnalogInput-ReadHoldingRegister-Float-lsw-msw_scale_0.5}                                     ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Float(lsw-msw)_scale(0.5).xml
${config_AnalogInput-ReadHoldingRegister-Signed32bit-lsw-msw_scale_0.5}                               ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Signed32bit(lsw-msw)_scale(0.5).xml
${config_AnalogInput-ReadHoldingRegister-Signed32bit-msw-lsw_scale_0.5}                               ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Signed32bit(msw-lsw)_scale(0.5).xml
${config_AnalogInput-ReadHoldingRegister-SignedSingleRegister_scale_0.5}                              ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-SignedSingleRegister_scale(0.5).xml
${config_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister_scale_0.5}                            ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister_scale(0.5).xml
${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-lsw-msw_scale_0.5}                             ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Unsigned32bit(lsw-msw)_scale(0.5).xml
${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-msw-lsw_scale_0.5}                             ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Unsigned32bit(msw-lsw)_scale(0.5).xml

${config_modbus_AnalogInput-ReadInputRegister-Float_scale_0.5}                                        ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Float_scale(0.5).xml
${config_modbus_AnalogInput-ReadInputRegister-Float-lsw-msw_scale_0.5}                                ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Float(lsw-msw)_scale(0.5).xml
${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-lsw-msw_scale_0.5}                          ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Signed32bit(lsw-msw)_scale(0.5).xml
${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-msw-lsw_scale_0.5}                          ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Signed32bit(msw-lsw)_scale(0.5).xml
${config_modbus_AnalogInput-ReadInputRegister-SignedSingleRegister_scale_0.5}                         ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-SignedSingleRegister_scale(0.5).xml
${config_modbus_AnalogInput-ReadInputRegister-Unsigned32bit-lsw-msw_scale_0.5}                        ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Unsigned32bit(lsw-msw)_scale(0.5).xml
${config_modbus_AnalogInput-ReadInputRegister-UnsignedSingleRegister_scale_0.5}                       ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-UnsignedSingleRegister_scale(0.5).xml
${config_modbus_AnalogInput-ReadInputRegister-Unsigned32bit-msw-lsw_scale_0.5}                        ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Unsigned32bit(msw-lsw)_scale(0.5).xml

${config_PulseCounters-ReadHoldingRegister-Signed32bit-lsw-msw_scale_0.5}                             ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Signed32bit(lsw-msw)_scale(0.5).xml
${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-lsw-msw_scale_0.5}                           ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Unsigned32bit(lsw-msw)_scale(0.5).xml
${config_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister_scale_0.5}                          ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister_scale(0.5).xml
${config_PulseCounters-ReadHoldingRegister-SignedSingleRegister_scale_0.5}                            ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-SignedSingleRegister_scale(0.5).xml
${config_PulseCounters-ReadHoldingRegister-Signed32bit-msw-lsw_scale_0.5}                             ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Signed32bit(msw-lsw)_scale(0.5).xml
${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-msw-lsw_scale_0.5}                           ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Unsigned32bit(msw-lsw)_scale(0.5).xml

#########################################Scale 2 cases ##############################################################################################################################

${config_AnalogInput-ReadHoldingRegister-Double_scale_2}                                            ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Double_scale(2).xml
${config_AnalogInput-ReadHoldingRegister-Float_scale_2}                                             ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Float_scale(2).xml
${config_AnalogInput-ReadHoldingRegister-Float-lsw-msw_scale_2}                                     ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Float(lsw-msw)_scale(2).xml
${config_AnalogInput-ReadHoldingRegister-Signed32bit-lsw-msw_scale_2}                               ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Signed32bit(lsw-msw)_scale(2).xml
${config_AnalogInput-ReadHoldingRegister-Signed32bit-msw-lsw_scale_2}                               ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Signed32bit(msw-lsw)_scale(2).xml
${config_AnalogInput-ReadHoldingRegister-SignedSingleRegister_scale_2}                              ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-SignedSingleRegister_scale(2).xml
${config_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister_scale_2}                            ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister_scale(2).xml
${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-lsw-msw_scale_2}                             ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Unsigned32bit(lsw-msw)_scale(2).xml
${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-msw-lsw_scale_2}                             ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Unsigned32bit(msw-lsw)_scale(2).xml

${config_modbus_AnalogInput-ReadInputRegister-Float_scale_2}                                        ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Float_scale(2).xml
${config_modbus_AnalogInput-ReadInputRegister-Float-lsw-msw_scale_2}                                ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Float(lsw-msw)_scale(2).xml
${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-lsw-msw_scale_2}                          ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Signed32bit(lsw-msw)_scale(2).xml
${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-msw-lsw_scale_2}                          ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Signed32bit(msw-lsw)_scale(2).xml
${config_modbus_AnalogInput-ReadInputRegister-SignedSingleRegister_scale_2}                         ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-SignedSingleRegister_scale(2).xml
${config_modbus_AnalogInput-ReadInputRegister-Unsigned32bit-lsw-msw_scale_2}                        ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Unsigned32bit(lsw-msw)_scale(2).xml
${config_modbus_AnalogInput-ReadInputRegister-UnsignedSingleRegister_scale_2}                       ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-UnsignedSingleRegister_scale(2).xml
${config_modbus_AnalogInput-ReadInputRegister-Unsigned32bit-msw-lsw_scale_2}                        ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Unsigned32bit(msw-lsw)_scale(2).xml

${config_PulseCounters-ReadHoldingRegister-Signed32bit-lsw-msw_scale_2}                             ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Signed32bit(lsw-msw)_scale(2).xml
${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-lsw-msw_scale_2}                           ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Unsigned32bit(lsw-msw)_scale(2).xml
${config_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister_scale_2}                          ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister_scale(2).xml
${config_PulseCounters-ReadHoldingRegister-SignedSingleRegister_scale_2}                            ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-SignedSingleRegister_scale(2).xml
${config_PulseCounters-ReadHoldingRegister-Signed32bit-msw-lsw_scale_2}                             ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Signed32bit(msw-lsw)_scale(2).xml
${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-msw-lsw_scale_2}                           ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Unsigned32bit(msw-lsw)_scale(2).xml

#########################################DeadBand ##############################################################################################################################
${config_AnalogInput-ReadHoldingRegister-Double_Deadband}                                            ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Double_deadband.xml
${config_AnalogInput-ReadHoldingRegister-Float_Deadband}                                             ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Float_Deadband.xml
${config_AnalogInput-ReadHoldingRegister-Float-lsw-msw_Deadband}                                     ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Float(lsw-msw)_deadband.xml
${config_AnalogInput-ReadHoldingRegister-Signed32bit-lsw-msw_Deadband}                               ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Signed32bit(lsw-msw)_deadband.xml
${config_AnalogInput-ReadHoldingRegister-Signed32bit-msw-lsw_Deadband}                               ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Signed32bit(msw-lsw)_deadband.xml
${config_AnalogInput-ReadHoldingRegister-SignedSingleRegister_Deadband}                              ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-SignedSingleRegister_deadband.xml
${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-msw-lsw-Deadband}                             ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Unsigned32bit-msw-lsw_deadband.xml
${config_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister-Deadband}                            ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister_deadband.xml
${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-lsw-msw-Deadband}                             ${ModbusFilesDir}/modbus_AnalogInput-ReadHoldingRegister-Unsigned32bit(lsw-msw)_deadband.xml


${config_AnalogInput-ReadInputRegister-Float_Deadband}                                             ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Float_deadband.xml
${config_AnalogInput-ReadInputRegister-Float-lsw-msw_Deadband}                                     ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Float(lsw-msw)_deadband.xml
${config_AnalogInput-ReadInputRegister-Signed32bit-lsw-msw_Deadband}                               ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Signed32bit(lsw-msw)_deadband.xml
${config_AnalogInput-ReadInputRegister-Signed32bit-msw-lsw_Deadband}                               ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Signed32bit(msw-lsw)_deadband.xml
${config_AnalogInput-ReadInputRegister-SignedSingleRegister_Deadband}                              ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-SignedSingleRegister_deadband.xml
${config_AnalogInput-ReadInputRegister-Unsigned32bit-msw-lsw-Deadband}                             ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Unsigned32bit-msw-lsw_deadband.xml
${config_AnalogInput-ReadInputRegister-UnsignedSingleRegister-Deadband}                            ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-UnsignedSingleRegister_deadband.xml
${config_AnalogInput-ReadInputRegister-Unsigned32bit-lsw-msw-Deadband}                             ${ModbusFilesDir}/modbus_AnalogInput-ReadInputRegister-Unsigned32bit(lsw-msw)_deadband.xml

${config_PulseCounters-ReadHoldingRegister-Signed32bit-lsw-msw_Deadband}                               ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Signed32bit(lsw-msw)_deadband.xml
${config_PulseCounters-ReadHoldingRegister-Signed32bit-msw-lsw_Deadband}                               ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Signed32bit(msw-lsw)_deadband.xml
${config_PulseCounters-ReadHoldingRegister-SignedSingleRegister_Deadband}                              ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-SignedSingleRegister_deadband.xml
${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-msw-lsw-Deadband}                             ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Unsigned32bit-msw-lsw_deadband.xml
${config_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister-Deadband}                            ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister_deadband.xml
${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-lsw-msw-Deadband}                             ${ModbusFilesDir}/modbus_PulseCounters-ReadHoldingRegister-Unsigned32bit(lsw-msw)_deadband.xml

*** Keywords ***
Check if all points received
    [Arguments]    ${recvdMsg}
    ${noofpoints}=    Get length    ${req_addr}
    Run keyword and continue on failure    Length Should Be    ${recvdMsg}    ${noofpoints}    msg=Didn't receive all points
    @{recv_addr}=    Create List
    FOR    ${msg}    IN    @{recvdMsg}
        ${msg_dict}=    Convert String to JSON    ${msg}
        ${startAddress}=    Get Value From Json    ${msg_dict}    startAddress
        Append To List    ${recv_addr}    ${startAddress}[0]
    END
    log    ${req_addr}
    log    ${recv_addr}
    List Should Contain Sub List    ${req_addr}    ${recv_addr}

verify received values
    [Arguments]    ${recvdMsg}   ${scale}=${1}     ${round}=1
    Log    ${recvdMsg}
    FOR    ${msg}    IN    @{recvdMsg}
        verify value    ${msg}    ${scale}   ${round}
    END
    Check if all points received    ${recvdMsg}

Check diagonostic point value is good
    [Arguments]    ${msg}
    ${data}=    evaluate    json.loads('''${msg}''')    json
    ${value}=    Get From Dictionary    ${data}    value
    Should be equal    ${value}    ${1}

Check diagonostic point value is bad
    [Arguments]    ${msg}
    ${data}=    evaluate    json.loads('''${msg}''')    json
    ${value}=    Get From Dictionary    ${data}    value
    Should be equal    ${value}    ${0}

check quality is invalid
    [Arguments]    ${msg}
    ${data}=    evaluate    json.loads('''${msg}''')    json
    ${quality}=    Get From Dictionary    ${data}    quality
    Should be equal    ${quality}    ${128}

check quality is connection lost
    [Arguments]    ${msg}
    ${data}=    evaluate    json.loads('''${msg}''')    json
    ${quality}=    Get From Dictionary    ${data}    quality
    Should be equal    ${quality}    ${8320}

check quality is good
    [Arguments]    ${msg}
    ${data}=    evaluate    json.loads('''${msg}''')    json
    ${quality}=    Get From Dictionary    ${data}    quality
    Should be equal    ${quality}    ${0}
Verify value in mqtt message
    [Arguments]    ${recvdMsg}    ${expectedValue}
    ${data}=    evaluate    json.loads('''${recvdMsg}''')    json
    ${actualValue}=    Get From Dictionary    ${data}    value
    Should Be Equal As Numbers    ${actualValue}    ${expectedValue}
*** Test Cases ***

ModbusM-Tcp-SingleIndication-ReadCoilStatus
    [Documentation]    = TCP-MODBUSM-G6-T1 =
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_SingleIndication-ReadCoilStatus}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher1
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher1  qos=${1}  timeout=${0}    limit=${6}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${6}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    01    02    03    04    05
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-SingleIndication-ReadDiscreteInput
    [Documentation]    = TCP-MODBUSM-G6-T2 =
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    delete communication logs
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_SingleIndication-ReadDiscreteInput}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher2
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher2  qos=${1}  timeout=${0}    limit=${6}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${6}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    01    02    03    04    05
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-SingleIndication-ReadHoldingRegister-SingleRegistertobeMappedtoSI
    [Documentation]    = TCP-MODBUSM-G6-T2 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_SingleIndication-ReadHoldingRegister-SingleRegistertobeMappedtoSI}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher21
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher21  qos=${1}  timeout=${0}    limit=${3}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    04    28
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-SingleIndication-ReadInputRegister-SingleRegistertobeMappedtoSI
    [Documentation]    = TCP-MODBUSM-G6-T2 =
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_SingleIndication-ReadInputRegister-SingleRegistertobeMappedtoSI}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher22
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher22  qos=${1}  timeout=${0}    limit=${3}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${3}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    04    28
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-DoubleIndication-ReadCoilStatus
    [Documentation]    = TCP-MODBUSM-G6-T3 =
    [Tags]    protocol_modbusmx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_DoubleIndication-ReadCoilStatus}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher3
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher3  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04   06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-DoubleIndication-ReadDiscreteInput
    [Documentation]    = TCP-MODBUSM-G6-T4 =
    [Tags]    protocol_modbusmx     
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_DoubleIndication-ReadDiscreteInput}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher3
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher3  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04   06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Double
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Double}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher51
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher51  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    08    12
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Float
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Float}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher52
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher52  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    08    12
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Float(lsw-msw)
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Float-lsw-msw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher53
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher53  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    16    18
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Signed32bit(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Signed32bit-lsw-msw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher54
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher54  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    20    22
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Signed32bit(msw-lsw)
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Signed32bit-msw-lsw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher55
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher55  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    24    26
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-SignedSingleRegister
            [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-SignedSingleRegister}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher56
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher56  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Unsigned32bit(lsw-msw)
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-lsw-msw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher57
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher57  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04    06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-UnsignedSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher58
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher58  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Unsigned32bit(msw-lsw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher5
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher5  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04   06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Float
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Float}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher61
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher61  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    08    12
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Float(lsw-msw)
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Float-lsw-msw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher62
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher62  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    16    18
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Signed32bit(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-lsw-msw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher63
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher63  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    20    22
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Signed32bit(msw-lsw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-msw-lsw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher64
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher64  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    24    26
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadInputRegister-SignedSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-SignedSingleRegister}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher65
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher65  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Unsigned32bit(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Unsigned32bit-lsw-msw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher66
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher66  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04    06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadInputRegister-UnsignedSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-UnsignedSingleRegister}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher67
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher67  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Unsigned32bit(msw-lsw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadInputRegister}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher6
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher6  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04   06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Signed32bit(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Signed32bit-lsw-msw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher68
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher68  qos=${1}  timeout=${0}    limit=${1}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    29
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Signed32bit(msw-lsw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Signed32bit-msw-lsw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher681
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher681  qos=${1}  timeout=${0}    limit=${1}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    29
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-SignedSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-SignedSingleRegister}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher682
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher682  qos=${1}  timeout=${0}    limit=${1}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    29
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Unsigned32bit(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-lsw-msw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher70
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher70  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04    06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-UnsignedSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher71
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher71  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}


ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Unsigned32bit(msw-lsw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher7
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher7  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04   06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}

ModbusM-Tcp-SingleCommand-ForceSingleCoil
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_SingleCommand-ForceSingleCoil}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak3
    ...    AND    post teardown actions
    ${frame}=    Create List    ${0x05}    ${0x64}    ${0x1a}    ${0xc4}    ${0x04}    ${0x00}    ${0x01}    ${0x00}    ${0x27}    ${0xfd}    ${0xc0}    ${0xc1}    ${0x05}    ${0x0c}    ${0x01}    ${0x28}    ${0x01}    ${0x00}    ${0x00}    ${0x00}    ${0x03}    ${0x01}    ${0x64}    ${0x00}    ${0x00}    ${0x00}    ${0xc5}    ${0x83}    ${0x64}    ${0x00}    ${0x00}    ${0x00}    ${0x00}    ${0x00}    ${0x5b}
    log    ${frame}
    Send dnp frame to slave and Subscribe    ${frame}    ${1}    modbus/command1

ModbusM-Tcp-SingleCommand-ForceSingleRegister-RegisterMappedto16SingleCommands
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_SingleCommand-ForceSingleRegister-RegisterMappedto16SingleCommands}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak3
    ...    AND    post teardown actions
    ${frame}=    Create List    ${0x05}    ${0x64}    ${0x1a}    ${0xc4}    ${0x04}    ${0x00}    ${0x01}    ${0x00}    ${0x27}    ${0xfd}    ${0xc0}    ${0xc1}    ${0x05}    ${0x0c}    ${0x01}    ${0x28}    ${0x01}    ${0x00}    ${0x00}    ${0x00}    ${0x03}    ${0x01}    ${0x64}    ${0x00}    ${0x00}    ${0x00}    ${0xc5}    ${0x83}    ${0x64}    ${0x00}    ${0x00}    ${0x00}    ${0x00}    ${0x00}    ${0x5b}
    log    ${frame}
    Send dnp frame to slave and Subscribe    ${frame}    ${1}    modbus/command2

ModbusM-Tcp-DoubleCommand-ForceMultipleCoils
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_DoubleCommand-ForceMultipleCoils}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak3
    ...    AND    post teardown actions
    ${frame}=    Create List    ${0x05}    ${0x64}    ${0x1a}    ${0xc4}    ${0x04}    ${0x00}    ${0x01}    ${0x00}    ${0x27}    ${0xfd}    ${0xc0}    ${0xc1}    ${0x05}    ${0x0c}    ${0x01}    ${0x28}    ${0x01}    ${0x00}    ${0x00}    ${0x00}    ${0x03}    ${0x01}    ${0x64}    ${0x00}    ${0x00}    ${0x00}    ${0xc5}    ${0x83}    ${0x64}    ${0x00}    ${0x00}    ${0x00}    ${0x00}    ${0x00}    ${0x5b}
    log    ${frame}
    Send dnp frame to slave and Subscribe    ${frame}    ${1}    modbus/command3

ModbusM-Tcp-AnalogOutputs-ForceSingleRegister-SignedSingleRegister
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogOutputs-ForceSingleRegister-SignedSingleRegister}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak3
    ...    AND    post teardown actions
    ${frame}=    Create List    ${0x05}    ${0x64}    ${0x14}    ${0xc4}    ${0x04}    ${0x00}    ${0x01}    ${0x00}    ${0x22}    ${0x0c}    ${0xc8}    ${0xcb}    ${0x05}    ${0x29}    ${0x01}    ${0x28}    ${0x01}    ${0x00}    ${0x00}    ${0x00}    ${0x06}    ${0xff}    ${0xff}    ${0xff}    ${0x00}    ${0xd6}    ${0x39}
    log    ${frame}
    Send dnp frame to slave and Subscribe    ${frame}    ${-250}    modbus/command4

ModbusM-Tcp-AnalogOutputs-ForceSingleRegister-UnsignedSingleRegister
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogOutputs-ForceSingleRegister-UnsignedSingleRegister}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak3
    ...    AND    post teardown actions
    ${frame}=    Create List    ${0x05}    ${0x64}    ${0x14}    ${0xc4}    ${0x04}    ${0x00}    ${0x01}    ${0x00}    ${0x22}    ${0x0c}    ${0xc7}    ${0xca}    ${0x05}    ${0x29}    ${0x01}    ${0x28}    ${0x01}    ${0x00}    ${0x00}    ${0x00}    ${0xfa}    ${0x00}    ${0x00}    ${0x00}    ${0x00}    ${0x49}    ${0x4a}
    log    ${frame}
    Send dnp frame to slave and Subscribe    ${frame}    ${250}    modbus/command5


ModbusM-Tcp-AnalogOutputs-ForceMultipleRegister-Float
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogOutputs-ForceMultipleRegister-Float}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak3
    ...    AND    post teardown actions
    ${frame}=    Create List    ${0x05}    ${0x64}    ${0x14}    ${0xc4}    ${0x04}    ${0x00}    ${0x01}    ${0x00}    ${0x22}    ${0x0c}    ${0xca}    ${0xcb}    ${0x05}    ${0x29}    ${0x03}    ${0x28}    ${0x01}    ${0x00}    ${0x00}    ${0x00}    ${0x1b}    ${0xd5}    ${0xe9}    ${0x3a}    ${0x00}    ${0x67}    ${0x09}
    log    ${frame}
    Send dnp frame to slave and Subscribe    ${frame}    ${0.001784}    modbus/command6



ModbusM-Tcp-AnalogOutputs-ForceMultipleRegister-Float(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogOutputs-ForceMultipleRegister-Float-lsw-msw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak3
    ...    AND    post teardown actions
    ${frame}=    Create List        ${0x05}    ${0x64}    ${0x14}    ${0xc4}    ${0x04}    ${0x00}    ${0x01}    ${0x00}    ${0x22}    ${0x0c}    ${0xc0}    ${0xc1}    ${0x05}    ${0x29}    ${0x03}    ${0x28}    ${0x01}    ${0x00}    ${0x00}    ${0x00}    ${0x96}    ${0x3e}    ${0xa0}    ${0x40}    ${0x00}    ${0x81}    ${0x73}
    log    ${frame}
    Send dnp frame to slave and Subscribe    ${frame}    ${5.00764}    modbus/command7



ModbusM-Tcp-AnalogOutputs-ForceMultipleRegister-Signed32bit(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogOutputs-ForceMultipleRegister-Signed32bit-lsw-msw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak3
    ...    AND    post teardown actions
    ${frame}=    Create List    ${0x05}    ${0x64}    ${0x14}    ${0xc4}    ${0x04}    ${0x00}    ${0x01}    ${0x00}    ${0x22}    ${0x0c}    ${0xc4}    ${0xc5}    ${0x05}    ${0x29}    ${0x01}    ${0x28}    ${0x01}    ${0x00}    ${0x00}    ${0x00}    ${0x21}    ${0x43}    ${0xff}    ${0xff}    ${0x00}    ${0xda}    ${0x27}
    log    ${frame}
    Send dnp frame to slave and Subscribe    ${frame}    ${-48351}    modbus/command8


ModbusM-Tcp-AnalogOutputs-ForceMultipleRegister-Signed32bit(msw-lsw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogOutputs-ForceMultipleRegister-Signed32bit-msw-lsw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak3
    ...    AND    post teardown actions
    ${frame}=    Create List    ${0x05}    ${0x64}    ${0x14}    ${0xc4}    ${0x04}    ${0x00}    ${0x01}    ${0x00}    ${0x22}    ${0x0c}    ${0xc4}    ${0xc5}    ${0x05}    ${0x29}    ${0x01}    ${0x28}    ${0x01}    ${0x00}    ${0x00}    ${0x00}    ${0x21}    ${0x43}    ${0xff}    ${0xff}    ${0x00}    ${0xda}    ${0x27}
    log    ${frame}
    Send dnp frame to slave and Subscribe    ${frame}    ${-48351}    modbus/command9

ModbusM-Tcp-AnalogOutputs-ForceMultipleRegister-Unsigned32bit(lsw-msw)
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogOutputs-ForceMultipleRegister-Unsigned32bit-lsw-msw}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${3}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak3
    ...    AND    post teardown actions
    ${frame}=    Create List    ${0x05}    ${0x64}    ${0x14}    ${0xc4}    ${0x04}    ${0x00}    ${0x01}    ${0x00}    ${0x22}    ${0x0c}    ${0xc7}    ${0xc8}    ${0x05}    ${0x29}    ${0x01}    ${0x28}    ${0x01}    ${0x00}    ${0x00}    ${0x00}    ${0x34}    ${0x12}    ${0xff}    ${0x7f}    ${0x00}    ${0x39}    ${0x97}
    log    ${frame}
    Send dnp frame to slave and Subscribe    ${frame}    ${2147422772}    modbus/command10

ModbusM-Tcp-CommunicationBreak1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_CommunicationBreak1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    ${recvdMsg_diag}=    MQTTLibrary.Subscribe    topic=modbus/Publisher/comm1/diag  qos=${1}  timeout=${0}    limit=${1}
    ${recvdMsg_point}=    MQTTLibrary.Subscribe    topic=modbus/Publisher/comm1/point  qos=${1}  timeout=${0}    limit=${15}
    Sleep    2s
    configure modbus simulator
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg_diag}    ${1}
    MQTTLibrary.Unsubscribe    topic=modbus/Publisher/comm1/point
    MQTTLibrary.Unsubscribe    topic=modbus/Publisher/comm1/diag
    Log    ${recvdMsg_diag}    formatter=repr
    Log    ${recvdMsg_point}    formatter=repr
    ${point_before_connecting}=    Set Variable    ${recvdMsg_point}[0]
    ${point_after_connecting}=    Set Variable    ${recvdMsg_point}[-1]
    Verify value    ${point_after_connecting}
    Check diagonostic point value is good    ${recvdMsg_diag}[0]
    check quality is invalid    ${point_before_connecting}
    check quality is good    ${point_after_connecting}

    ${recvdMsg_diag}=    MQTTLibrary.Subscribe    topic=modbus/Publisher/comm1/diag  qos=${1}  timeout=${0}    limit=${1}
    ${recvdMsg_point}=    MQTTLibrary.Subscribe    topic=modbus/Publisher/comm1/point  qos=${1}  timeout=${0}    limit=${15}
    stop modbus simulator
    Sleep    10s
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg_diag}    ${1}
    Log    ${recvdMsg_diag}    formatter=repr
    Log    ${recvdMsg_point}    formatter=repr
    ${point_after_disconnecting}=    Set Variable    ${recvdMsg_point}[-1]
    Check diagonostic point value is bad    ${recvdMsg_diag}[0]
    check quality is connection lost    ${point_after_disconnecting}
    MQTTLibrary.Unsubscribe    topic=modbus/Publisher/comm1/point
    MQTTLibrary.Unsubscribe    topic=modbus/Publisher/comm1/diag


ModbusM-Tcp-DiagnosticPoint1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx    not_ready 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_DiagnosticPoint1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    ${recvdMsg_diag}=    MQTTLibrary.Subscribe    topic=modbus/Publisher/diagnostic/diag  qos=${1}  timeout=${0}    limit=${1}
    Wait Until Keyword Succeeds    60x    1s    Length should be    ${recvdMsg_diag}    ${5}
    MQTTLibrary.Unsubscribe    topic=modbus/Publisher/diagnostic/diag
    Log    ${recvdMsg_diag}    formatter=repr
    ${last_diag_point}=    Set Variable    ${recvdMsg_diag}[-1]
    Check diagonostic point value is bad    ${last_diag_point}

ModbusM-Tcp-Transaction ID Handling
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Pull and tag docker image from repo    ${TestSimDockImgeNme}
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_transactionId}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords     Stop test server  
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/publish
    ...    AND    Close all connections  
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak4

    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/publish  qos=${1}  timeout=${0}
    Check whether process port established    sgl.hex    1883
    Start modbus server      9099    ${2}    ${2}
    Wait Until Keyword Succeeds     10x     1s      Checking Value And Quality    ${recvdMsg}[-1]    ${2}    ${0}
    Log     ${recvdMsg}

    MQTTLibrary.Unsubscribe    topic=modbus/publish

    ${recvdMsg1}=    MQTTLibrary.Subscribe    topic=modbus/publish  qos=${1}  timeout=${0}
    Check whether process port established    sgl.hex    1883
    Start modbus server      9099    ${1}    ${3}                 #starting server with a different value but with mismatching transcation id response
    Wait Until Keyword Succeeds     10x     1s      Checking Value And Quality    ${recvdMsg1}[-1]    ${2}    ${8320}
    Log    ${recvdMsg1}

ModbusTCPMaster-CommandResponseTransactionIDMismatch
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Pull and tag docker image from repo    ${CommandTestSimDockImgeNme}
    ...    AND    Setup 2030.5 server   
    ...    AND    Set modbus ip in configuration file    ${config_modbusTcp_Ieee20305_CommandTest}
    ...    AND    Set 2030.5 ip in configuration file    ${test_config_file}  
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${ModbusFilesDir}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${ieee20305_srv_modbusTcp_Ieee20305_CommandTest}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    # ...    AND    Setup Command Test server
    
    [Teardown]    Run Keywords     Stop Modbus Command Test Sever
    ...    AND    Remove 2030.5server  
    ...    AND    Close all connections  
    ...    AND    modbus fetch log and check Leak4

    ${simrc}=    Start Modbus Command Handling Server    1666    ${1}    ${45}
    Should Be Equal As Numbers    ${simrc}    ${25}               #expecting return code 25 for success case

ModbusTCPMaster-CommandResponseFunctioncodeMismatch
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    Setup 2030.5 server   
    ...    AND    Set modbus ip in configuration file    ${config_modbusTcp_Ieee20305_CommandTest}
    ...    AND    Set 2030.5 ip in configuration file    ${test_config_file}  
    ...    AND    Put config in Bundle and download configuration    ${test_config_file}    ${ModbusFilesDir}/configWrapper    ConfigWrapper.tar.gz
    ...    AND    start 2030.5 server    blank=${1}
    ...    AND    Configure 2030.5 server    ${ieee20305_srv_modbusTcp_Ieee20305_CommandTest}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    # ...    AND    Setup Command Test server

    [Teardown]    Run Keywords    Stop Modbus Command Test Sever
    ...    AND    Remove 2030.5server  
    ...    AND    Close all connections 
    ...    AND    modbus fetch log and check Leak4

    ${simrc}=    Start Modbus Command Handling Server    1666    ${2}    ${35}
    Should Be Equal As Numbers    ${simrc}    ${25}                #expecting return code 25 for success case


#############################################Scale 0.1 #######################################################-
ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Double-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Double_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher51
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher51  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    08    12
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Float-Scale-0.1
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Float_scale_0.1}     
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher52
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher52  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    08    12
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Float(lsw-msw)-Scale-0.1
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Float-lsw-msw_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher53
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher53  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    16    18
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Signed32bit(lsw-msw)-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Signed32bit-lsw-msw_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher54
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher54  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    20    22
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Signed32bit(msw-lsw)-Scale-0.1
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Signed32bit-msw-lsw_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher55
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher55  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    24    26
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-SignedSingleRegister-Scale-0.1
            [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-SignedSingleRegister_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher56
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher56  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Unsigned32bit(lsw-msw)-Scale-0.1
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-lsw-msw_scale_0.1} 
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher57
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher57  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04    06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-UnsignedSingleRegister-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher58
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher58  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Unsigned32bit(msw-lsw)-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-msw-lsw_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher5
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher5  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04   06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Float-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Float_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher61
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher61  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    08    12
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Float(lsw-msw)-Scale-0.1
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Float-lsw-msw_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher62
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher62  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    16    18
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Signed32bit(lsw-msw)-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-lsw-msw_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher63
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher63  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    20    22
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Signed32bit(msw-lsw)-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-msw-lsw_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher64
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher64  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    24    26
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadInputRegister-SignedSingleRegister-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-SignedSingleRegister_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher65
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher65  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Unsigned32bit(lsw-msw)-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Unsigned32bit-lsw-msw_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher66
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher66  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04    06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-AnalogInput-ReadInputRegister-UnsignedSingleRegister-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-UnsignedSingleRegister_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher67
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher67  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}    ${0.1}
ModbusM-Tcp-AnalogInput-ReadInputRegister-Unsigned32bit(msw-lsw)-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Unsigned32bit-msw-lsw_scale_0.1} 
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher6
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher6  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04   06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.1}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Signed32bit(lsw-msw)-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Signed32bit-lsw-msw_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher68
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher68  qos=${1}  timeout=${0}    limit=${1}
    configure modbus simulator     
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    29
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${0.1}     ${0}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Signed32bit(msw-lsw)-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Signed32bit-msw-lsw_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher681
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher681  qos=${1}  timeout=${0}    limit=${1}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    29
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${0.1}     ${0}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-SignedSingleRegister-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-SignedSingleRegister_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher682
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher682  qos=${1}  timeout=${0}    limit=${1}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    29
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${0.1}     ${0}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Unsigned32bit(lsw-msw)-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =  
    #Bug in the firware   register value = 2952790026 but after applying .1 scale factor we are getting 4160749569
    [Tags]    protocol_modbusmx    not_ready 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-lsw-msw_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher70
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher70  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04    06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${0.1}     ${0}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-UnsignedSingleRegister-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher71
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher71  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${0.1}     ${0}


ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Unsigned32bit(msw-lsw)-Scale-0.1
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-msw-lsw_scale_0.1}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher7
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher7  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04   06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${0.1}     ${0}

#############################################Scale 0.5 #######################################################-
ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Double-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Double_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher51
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher51  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    08    12
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Float-Scale-0.5
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Float_scale_0.5}     
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher52
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher52  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    08    12
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Float(lsw-msw)-Scale-0.5
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Float-lsw-msw_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher53
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher53  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    16    18
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Signed32bit(lsw-msw)-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Signed32bit-lsw-msw_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher54
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher54  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    20    22
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Signed32bit(msw-lsw)-Scale-0.5
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Signed32bit-msw-lsw_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher55
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher55  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    24    26
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-SignedSingleRegister-Scale-0.5
            [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-SignedSingleRegister_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher56
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher56  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Unsigned32bit(lsw-msw)-Scale-0.5
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-lsw-msw_scale_0.5} 
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher57
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher57  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04    06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-UnsignedSingleRegister-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher58
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher58  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Unsigned32bit(msw-lsw)-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-msw-lsw_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher5
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher5  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04   06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Float-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Float_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher61
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher61  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    08    12
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Float(lsw-msw)-Scale-0.5
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Float-lsw-msw_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher62
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher62  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    16    18
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Signed32bit(lsw-msw)-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-lsw-msw_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher63
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher63  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    20    22
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Signed32bit(msw-lsw)-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-msw-lsw_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher64
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher64  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    24    26
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadInputRegister-SignedSingleRegister-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-SignedSingleRegister_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher65
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher65  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Unsigned32bit(lsw-msw)-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Unsigned32bit-lsw-msw_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher66
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher66  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04    06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-AnalogInput-ReadInputRegister-UnsignedSingleRegister-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-UnsignedSingleRegister_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher67
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher67  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}    ${0.5}
ModbusM-Tcp-AnalogInput-ReadInputRegister-Unsigned32bit(msw-lsw)-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Unsigned32bit-msw-lsw_scale_0.5} 
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher6
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher6  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04   06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${0.5}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Signed32bit(lsw-msw)-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Signed32bit-lsw-msw_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher68
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher68  qos=${1}  timeout=${0}    limit=${1}
    configure modbus simulator     
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    29
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${0.5}     ${0}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Signed32bit(msw-lsw)-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Signed32bit-msw-lsw_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher681
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher681  qos=${1}  timeout=${0}    limit=${1}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    29
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${0.5}     ${0}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-SignedSingleRegister-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-SignedSingleRegister_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher682
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher682  qos=${1}  timeout=${0}    limit=${1}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    29
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${0.5}     ${0}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Unsigned32bit(lsw-msw)-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =  
    #Bug in the firware   register value = 2952790026 but after applying .1 scale factor we are getting 4160749569
    [Tags]    protocol_modbusmx    not_ready 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-lsw-msw_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher70
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher70  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04    06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${0.5}     ${0}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-UnsignedSingleRegister-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher71
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher71  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${0.5}     ${0}


ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Unsigned32bit(msw-lsw)-Scale-0.5
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-msw-lsw_scale_0.5}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher7
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher7  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04   06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${0.5}     ${0}


#############################################Scale 2 #######################################################-
ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Double-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Double_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher51
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher51  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    08    12
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Float-Scale-2
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Float_scale_2}     
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher52
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher52  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    08    12
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Float(lsw-msw)-Scale-2
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Float-lsw-msw_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher53
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher53  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    16    18
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Signed32bit(lsw-msw)-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Signed32bit-lsw-msw_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher54
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher54  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    20    22
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Signed32bit(msw-lsw)-Scale-2
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Signed32bit-msw-lsw_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher55
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher55  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    24    26
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-SignedSingleRegister-Scale-2
            [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx    
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-SignedSingleRegister_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher56
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher56  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Unsigned32bit(lsw-msw)-Scale-2
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-lsw-msw_scale_2} 
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher57
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher57  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04    06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-UnsignedSingleRegister-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher58
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher58  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Unsigned32bit(msw-lsw)-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-msw-lsw_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher5
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher5  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04   06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Float-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Float_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher61
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher61  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    08    12
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Float(lsw-msw)-Scale-2
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Float-lsw-msw_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher62
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher62  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    16    18
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Signed32bit(lsw-msw)-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-lsw-msw_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher63
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher63  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    20    22
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Signed32bit(msw-lsw)-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Signed32bit-msw-lsw_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher64
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher64  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    24    26
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadInputRegister-SignedSingleRegister-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-SignedSingleRegister_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher65
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher65  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Unsigned32bit(lsw-msw)-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Unsigned32bit-lsw-msw_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher66
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher66  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04    06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-AnalogInput-ReadInputRegister-UnsignedSingleRegister-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-UnsignedSingleRegister_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher67
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher67  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}    ${2}
ModbusM-Tcp-AnalogInput-ReadInputRegister-Unsigned32bit(msw-lsw)-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_modbus_AnalogInput-ReadInputRegister-Unsigned32bit-msw-lsw_scale_2} 
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher6
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher6  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04   06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}        ${2}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Signed32bit(lsw-msw)-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx    not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Signed32bit-lsw-msw_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher68
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher68  qos=${1}  timeout=${0}    limit=${1}
    configure modbus simulator     
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    29
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${2}     ${0}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Signed32bit(msw-lsw)-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Signed32bit-msw-lsw_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher681
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher681  qos=${1}  timeout=${0}    limit=${1}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    29
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${2}     ${0}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-SignedSingleRegister-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-SignedSingleRegister_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher682
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher682  qos=${1}  timeout=${0}    limit=${1}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    29
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${2}     ${0}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Unsigned32bit(lsw-msw)-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =  
    #Bug in the firware   register value = 2952790026 but after applying .1 scale factor we are getting 4160749569
    [Tags]    protocol_modbusmx      not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-lsw-msw_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher70
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher70  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04    06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${2}     ${0}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-UnsignedSingleRegister-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx   not_ready
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher71
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher71  qos=${1}  timeout=${0}    limit=${2}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    25    27
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${2}     ${0}


ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Unsigned32bit(msw-lsw)-Scale-2
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-msw-lsw_scale_2}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher7
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher7  qos=${1}  timeout=${0}    limit=${4}
    configure modbus simulator
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${4}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    @{req_addr}=    Create List    00    02    04   06
    set Test Variable    ${req_addr}
    verify received values    ${recvdMsg}    ${2}     ${0}

#############################################DeadBand Testing#######################################################-
ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Double-DeadBand-1000
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Double_Deadband}     
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher51
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher51  qos=${1}  timeout=${0}    limit=${5}
    Write value to Modbus simulator    ${3}    ${08}     40E6 3323
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${45465.09375} 
    Write Holding Registers value to Modbus simulator   ${08}    40E6 4324   #45593.125000     
    #deadband is 1000  differenc(128.03125)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${08}    40E7 3323 
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${47513.093750}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Float-DeadBand-500
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Float_Deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher52
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher52  qos=${1}  timeout=${0}    limit=${5}
    Write value to Modbus simulator    ${3}    ${08}     45D6 3323   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${6854.392090} 
    Write Holding Registers value to Modbus simulator   ${08}    45E0 2393   #7172.446777  
    #deadband is 500  differenc(318.054687)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${08}    45E9 3413    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${7462.509277}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Float(lsw-msw)-DeadBand-500
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Float-lsw-msw_Deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher53
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher53  qos=${1}  timeout=${0}    limit=${5}
    Write value to Modbus simulator    ${3}    ${18}     3323 45D6   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${6854.392090} 
    Write Holding Registers value to Modbus simulator   ${18}    2393 45E0   #7172.446777  
    #deadband is 500  differenc(318.054687)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${18}    3413 45E9    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${7462.509277}
ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Signed32bit(lsw-msw)-DeadBand-200
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Signed32bit-lsw-msw_Deadband} 
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher54
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher54  qos=${1}  timeout=${0}    limit=${5}
    Write Holding Registers value to Modbus simulator   ${20}    FB50 FFFF   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${-1200} 
    Write Holding Registers value to Modbus simulator   ${20}    FBE6 FFFF   #-1050  
    #deadband is 200  differenc(150)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${20}    FC7C FFFF    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${-900}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Signed32bit(msw-lsw)-DeadBand-200
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Signed32bit-msw-lsw_Deadband}   
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher55
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher55  qos=${1}  timeout=${0}    limit=${5}
    Write Holding Registers value to Modbus simulator   ${24}    FFFF FB50   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${-1200} 
    Write Holding Registers value to Modbus simulator   ${24}    FFFF FBE6   #-1050  
    #deadband is 200  differenc(150)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${24}    FFFF FC7C    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${-900}
ModbusM-Tcp-AnalogInput-ReadHoldingRegister-SignedSingleRegister-DeadBand-10
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-SignedSingleRegister_Deadband}  
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher56
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher56  qos=${1}  timeout=${0}    limit=${5}
    Write Holding Registers value to Modbus simulator   ${25}    FFE0   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${-32} 
    Write Holding Registers value to Modbus simulator   ${25}    FFE4  #-28
    #deadband is 10  differenc(4)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${25}    FFF4    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${-12}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Unsigned32bit(lsw-msw)-Deadband-100
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-lsw-msw-Deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher57
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher57  qos=${1}  timeout=${0}    limit=${4}
    Write Holding Registers value to Modbus simulator   ${0}    18B4 0000   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${6324} 
    Write Holding Registers value to Modbus simulator   ${0}    1900 0000   #6400  
    #deadband is 500  differenc(76)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${0}    210F 0000    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${8463}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-UnsignedSingleRegister-Deadband-33
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-UnsignedSingleRegister-Deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher58
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher58  qos=${1}  timeout=${0}    limit=${2}
    Write Holding Registers value to Modbus simulator   ${25}    065c   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${1628} 
    Write Holding Registers value to Modbus simulator   ${25}    0672   #1650  
    #deadband is 33  differenc(22)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${25}    0708    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${1800}

ModbusM-Tcp-AnalogInput-ReadHoldingRegister-Unsigned32bit(msw-lsw)-Deadband-100
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadHoldingRegister-Unsigned32bit-msw-lsw-Deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher5
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher5  qos=${1}  timeout=${0}    limit=${4}
    Write Holding Registers value to Modbus simulator   ${0}    0000 18B4   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${6324} 
    Write Holding Registers value to Modbus simulator   ${0}    0000 1900   #6400  
    #deadband is 100  differenc(76)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${0}    0000 210F   
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${8463}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Float-DeadBand-500
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadInputRegister-Float_Deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher61
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher61  qos=${1}  timeout=${0}    limit=${5}
    Write Input Registers value to Modbus simulator    ${08}     45D6 3323   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${6854.392090} 
    Write Input Registers value to Modbus simulator   ${08}    45E0 2393   #7172.446777  
    #deadband is 500  differenc(318.054687)
    sleep   2s
    Write Input Registers value to Modbus simulator   ${08}    45E9 3413    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${7462.509277}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Float(lsw-msw)-DeadBand-500
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadInputRegister-Float-lsw-msw_Deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher62
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher62  qos=${1}  timeout=${0}    limit=${5}
    Write Input Registers value to Modbus simulator    ${16}     3323 45D6   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${6854.392090} 
    Write Input Registers value to Modbus simulator   ${16}    2393 45E0   #7172.446777  
    #deadband is 500  differenc(318.054687)
    sleep   2s
    Write Input Registers value to Modbus simulator   ${16}    3413 45E9    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${7462.509277}
ModbusM-Tcp-AnalogInput-ReadInputRegister-Signed32bit(lsw-msw)-DeadBand-200
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadInputRegister-Signed32bit-lsw-msw_Deadband} 
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher63
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher63  qos=${1}  timeout=${0}    limit=${5}
    Write Input Registers value to Modbus simulator   ${20}    FB50 FFFF   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${-1200} 
    Write Input Registers value to Modbus simulator   ${20}    FBE6 FFFF   #-1050  
    #deadband is 200  differenc(150)
    sleep   2s
    Write Input Registers value to Modbus simulator   ${20}    FC7C FFFF    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${-900}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Signed32bit(msw-lsw)-DeadBand-200
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadInputRegister-Signed32bit-msw-lsw_Deadband}   
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher64
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher64  qos=${1}  timeout=${0}    limit=${5}
    Write Input Registers value to Modbus simulator   ${24}    FFFF FB50   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${-1200} 
    Write Input Registers value to Modbus simulator   ${24}    FFFF FBE6   #-1050  
    #deadband is 200  differenc(150)
    sleep   2s
    Write Input Registers value to Modbus simulator   ${24}    FFFF FC7C    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${-900}
ModbusM-Tcp-AnalogInput-ReadInputRegister-SignedSingleRegister-DeadBand-10
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadInputRegister-SignedSingleRegister_Deadband}  
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher65
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher65  qos=${1}  timeout=${0}    limit=${5}
    Write Input Registers value to Modbus simulator   ${25}    FFE0   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${-32} 
    Write Input Registers value to Modbus simulator   ${25}    FFE4  #-28
    #deadband is 10  differenc(4)
    sleep   2s
    Write Input Registers value to Modbus simulator   ${25}    FFF4    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${-12}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Unsigned32bit(lsw-msw)-Deadband-100
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadInputRegister-Unsigned32bit-lsw-msw-Deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher66
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher66  qos=${1}  timeout=${0}    limit=${4}
    Write Input Registers value to Modbus simulator   ${0}    18B4 0000   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${6324} 
    Write Input Registers value to Modbus simulator   ${0}    1900 0000   #6400  
    #deadband is 500  differenc(76)
    sleep   2s
    Write Input Registers value to Modbus simulator   ${0}    210F 0000    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${8463}

ModbusM-Tcp-AnalogInput-ReadInputRegister-UnsignedSingleRegister-Deadband-33
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadInputRegister-UnsignedSingleRegister-Deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher67
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher67  qos=${1}  timeout=${0}    limit=${2}
    Write Input Registers value to Modbus simulator   ${25}    065c   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${1628} 
    Write Input Registers value to Modbus simulator   ${25}    0672   #1650  
    #deadband is 33  differenc(22)
    sleep   2s
    Write Input Registers value to Modbus simulator   ${25}    0708    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${1800}

ModbusM-Tcp-AnalogInput-ReadInputRegister-Unsigned32bit(msw-lsw)-Deadband-100
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_AnalogInput-ReadInputRegister-Unsigned32bit-msw-lsw-Deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher6
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher6  qos=${1}  timeout=${0}    limit=${4}
    Write Input Registers value to Modbus simulator   ${0}    0000 18B4   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${6324} 
    Write Input Registers value to Modbus simulator   ${0}    0000 1900   #6400  
    #deadband is 100  differenc(76)
    sleep   2s
    Write Input Registers value to Modbus simulator   ${0}    0000 210F   
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${8463}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Signed32bit(lsw-msw)-DeadBand-200
    [Documentation]    = TCP-MODBUSM-G6-T5 
#bug in firmware signed registers are allowed but the signed values are getting converted to unsigned integers)(-1200) ~ 2s compliment of 4294966096.0 = -1200
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Signed32bit-lsw-msw_Deadband} 
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher68
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher68  qos=${1}  timeout=${0}    limit=${5}
    Write Holding Registers value to Modbus simulator   ${24}    04B0 0000  
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${1200} 
    Write Holding Registers value to Modbus simulator   ${24}    0546 0000   #1350  
    #deadband is 200  differenc(150)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${24}    05DC 0000      
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${1500}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Signed32bit(msw-lsw)-DeadBand-200
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Signed32bit-msw-lsw_Deadband}   
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher681
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher681  qos=${1}  timeout=${0}    limit=${5}
    Write Holding Registers value to Modbus simulator   ${24}    0000 04B0   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${1200} 
    Write Holding Registers value to Modbus simulator   ${24}    0000 0546   #1350  
    #deadband is 200  differenc(150)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${24}    0000 05DC    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${1500}
ModbusM-Tcp-PulseCounters-ReadHoldingRegister-SignedSingleRegister-DeadBand-10
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-SignedSingleRegister_Deadband}  
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher682
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher682  qos=${1}  timeout=${0}    limit=${5}
    Write Holding Registers value to Modbus simulator   ${24}    0020   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${32} 
    Write Holding Registers value to Modbus simulator   ${24}    0024  #36
    #deadband is 10  differenc(4)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${24}    002D    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${45}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Unsigned32bit(lsw-msw)-Deadband-100
        [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-lsw-msw-Deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher70
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher70  qos=${1}  timeout=${0}    limit=${4}
    Write Holding Registers value to Modbus simulator   ${0}    18B4 0000   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${6324} 
    Write Holding Registers value to Modbus simulator   ${0}    1900 0000   #6400  
    #deadband is 500  differenc(76)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${0}    210F 0000    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${8463}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-UnsignedSingleRegister-Deadband-33
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-UnsignedSingleRegister-Deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher71
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher71  qos=${1}  timeout=${0}    limit=${2}
    Write Holding Registers value to Modbus simulator   ${25}    065c   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${1628} 
    Write Holding Registers value to Modbus simulator   ${25}    0672   #1650  
    #deadband is 33  differenc(22)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${25}    0708    
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${1800}

ModbusM-Tcp-PulseCounters-ReadHoldingRegister-Unsigned32bit(msw-lsw)-Deadband-100
    [Documentation]    = TCP-MODBUSM-G6-T5 =
    [Tags]    protocol_modbusmx 
    [setup]    Run Keywords    Open Connection And Log In     ${DEV_IP}    ${USERNAME}    ${PASSWORD}
    ...    AND    start modbus simulator
    ...    AND    configure modbus simulator    /opt/reg_config_zeros.json
    ...    AND    Set broker ip and modbus ip in configuration file    ${config_PulseCounters-ReadHoldingRegister-Unsigned32bit-msw-lsw-Deadband}
    ...    AND    make bundle and download configuration    ${test_config_file}
    ...    AND    Apply configuration
    ...    AND    Start_Traff_Monitor    ${1}    ${2}
    ...    AND    Check whether process port established    sgl.hex    1883
    ...    AND    MQTTLibrary.Connect    ${broker_address}    clean_session=${true}
    ...    AND    Enable Mosquitto Broker Logging
    [Teardown]    Run Keywords    stop modbus simulator
    ...    AND    MQTTLibrary.Unsubscribe    topic=modbus/Publisher7
    ...    AND    MQTTLibrary.Disconnect
    ...    AND    modbus fetch log and check Leak
    ...    AND    post teardown actions
    Log    Subscribing...
    ${recvdMsg}=    MQTTLibrary.Subscribe    topic=modbus/Publisher7  qos=${1}  timeout=${0}    limit=${4}
    Write Holding Registers value to Modbus simulator   ${0}    0000 18B4   
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${1}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[0]   ${6324} 
    Write Holding Registers value to Modbus simulator   ${0}    0000 1900   #6400  
    #deadband is 100  differenc(76)
    sleep   2s
    Write Holding Registers value to Modbus simulator   ${0}    0000 210F   
    sleep   2s
    Wait Until Keyword Succeeds    10x    1s    Length should be    ${recvdMsg}    ${2}
    Log    ${recvdMsg}
    Should Not Be Empty    ${recvdMsg}
    Verify value in mqtt message  ${recvdMsg}[1]   ${8463}