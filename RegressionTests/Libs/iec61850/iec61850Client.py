import iec61850
import time
import struct
import os
import sys
from ctypes import c_void_p,c_int,CFUNCTYPE,CDLL,c_uint,c_char_p,create_string_buffer

iec61850ClientCon = None
iec61850ReportReference = None
mmsValue = None
def ReportCallbackHandler(param,ptr):
    global mmsValue
    print("Handler")
    print((type(ptr)))
    print(ptr)
    iec61850LastReportReceived = iec61850.ClientReport_FromInt(ptr)
    mmsValue = iec61850.ClientReport_getDataSetValues(iec61850LastReportReceived)
    print(("Got report: " + str(iec61850.ClientReport_getRcbReference(iec61850LastReportReceived))))


CB_PROTO=CFUNCTYPE(None, c_void_p, c_void_p)
cbinst=CB_PROTO(ReportCallbackHandler)
val = c_int()
api=CDLL("libiec61850.so")
ReportHandler=api.IedConnection_installReportHandlerAddr
ReportHandler.argtypes=[c_uint, c_char_p, c_char_p, CB_PROTO, c_void_p]
ReportHandler.restype = None

def ConnectTo61850Server(ipaddr,port):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            DisconnectFrom61850Server()

        iec61850ClientCon = iec61850.IedConnection_create()
        error = iec61850.IedConnection_connect(iec61850ClientCon, ipaddr, port)
        if (error != iec61850.IED_ERROR_OK):
            print(("Failed to connect to %s:%i\n"%(ipaddr, port)))
            return False
    except Exception as e:
        print (e)
        return False
    return True


def DisconnectFrom61850Server():
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            iec61850.IedConnection_close(iec61850ClientCon)
            iec61850.IedConnection_destroy(iec61850ClientCon)
            iec61850ClientCon = None
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)

def ReadQualityDataFrom61850Server(dataReference, FC):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            [data, error] = iec61850.IedConnection_readQualityValue(iec61850ClientCon, dataReference, FC)
            print(data)
            return data
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return None

def ReadTimeStampDataFrom61850Server(dataReference, FC):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            timeStamp = iec61850.Timestamp_create()
            [data, error] = iec61850.IedConnection_readTimestampValue(iec61850ClientCon, dataReference, FC, timeStamp)
            msEpoch = iec61850.Timestamp_getTimeInMs(timeStamp)
            print(msEpoch)
            return msEpoch
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return None

def ReadUInt32DataFrom61850Server(dataReference, FC):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            [data, error] = iec61850.IedConnection_readUnsigned32Value(iec61850ClientCon, dataReference, FC)
            print(data)
            return data
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return None


def ReadInt64DataFrom61850Server(dataReference, FC):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            [data, error] = iec61850.IedConnection_readInt64Value(iec61850ClientCon, dataReference, FC)
            print(data)
            return data
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return None

def ReadInt32DataFrom61850Server(dataReference, FC):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            [data, error] = iec61850.IedConnection_readInt32Value(iec61850ClientCon, dataReference, FC)
            print(data)
            return data
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return None

def ReadStringDataFrom61850Server(dataReference, FC):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            [data, error] = iec61850.IedConnection_readStringValue(iec61850ClientCon, dataReference, FC)
            print(data)
            return data
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return None

def ReadFloatDataFrom61850Server(dataReference, FC):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            [data, error] = iec61850.IedConnection_readFloatValue(iec61850ClientCon, dataReference, FC)
            print(data)
            return data
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return None

def ReadBooleanDataFrom61850Server(dataReference, FC):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            [data, error] = iec61850.IedConnection_readBooleanValue(iec61850ClientCon, dataReference, FC)
            print(data)
            return data
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return None


def DirectOperateInt8(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newIntegerFromInt8(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def DirectOperateInt16(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newIntegerFromInt16(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def DirectOperateInt32(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newIntegerFromInt32(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def DirectOperateInt64(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newIntegerFromInt64(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def DirectOperateUInt32(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newUnsignedFromUint32(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def DirectOperateFloat(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newFloat(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def DirectOperateDouble(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newDouble(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def DirectOperateBoolean(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newBoolean(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False


def SelectWithValueInt8(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_selectWithValue(ctrlObjClient,iec61850.MmsValue_newIntegerFromInt8(ctlVal))
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newIntegerFromInt8(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def SelectWithValueInt16(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_selectWithValue(ctrlObjClient,iec61850.MmsValue_newIntegerFromInt16(ctlVal))
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newIntegerFromInt16(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def SelectWithValueInt32(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_selectWithValue(ctrlObjClient,iec61850.MmsValue_newIntegerFromInt32(ctlVal))
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newIntegerFromInt32(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def SelectWithValueInt64(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_selectWithValue(ctrlObjClient,iec61850.MmsValue_newIntegerFromInt64(ctlVal))
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newIntegerFromInt64(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def SelectWithValueUInt32(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_selectWithValue(ctrlObjClient,iec61850.MmsValue_newUnsignedFromUint32(ctlVal))
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newUnsignedFromUint32(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def SelectWithValueFloat(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_selectWithValue(ctrlObjClient,iec61850.MmsValue_newFloat(ctlVal))
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newFloat(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def SelectWithValueDouble(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_selectWithValue(ctrlObjClient,iec61850.MmsValue_newDouble(ctlVal))
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newDouble(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def SelectWithValueBoolean(dataReference, ctlVal):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            iec61850.ControlObjectClient_setOrigin(ctrlObjClient, "Robot",1)
            ctrlOper = iec61850.ControlObjectClient_selectWithValue(ctrlObjClient,iec61850.MmsValue_newBoolean(ctlVal))
            ctrlOper = iec61850.ControlObjectClient_operate(ctrlObjClient,iec61850.MmsValue_newBoolean(ctlVal),0)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def SelectControl(dataReference):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            ctrlOper = iec61850.ControlObjectClient_select(ctrlObjClient)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False

def CancelControl(dataReference):
    global iec61850ClientCon
    try:
        if iec61850ClientCon is not None:
            ctrlObjClient = iec61850.ControlObjectClient_create(dataReference, iec61850ClientCon)
            ctrlOper = iec61850.ControlObjectClient_cancel(ctrlObjClient)
            iec61850.ControlObjectClient_destroy(ctrlObjClient)
            return True
        else:
            print("Connection is already closed.")
    except Exception as e:
        print(e)
    return False



def EnableReport(rcbReference):
    global iec61850ClientCon,iec61850ReportReference,ReportHandler
    print("EnableReport")
    addr=iec61850.IedConnection_ToAddress(iec61850ClientCon)
    #iec61850.IedConnection_installReportHandler(iec61850ClientCon, , ReportCallbackFunction, None)
    print(rcbReference)
    #iec61850ReportReference = iec61850.ClientReportControlBlock_create(rcbReference)
    [iec61850ReportReference,error] = iec61850.IedConnection_getRCBValues(iec61850ClientCon,rcbReference, None)
    rptRef=create_string_buffer(rcbReference)
    print(("ReportId:.............   "+iec61850.ClientReportControlBlock_getRptId(iec61850ReportReference)))
    rptID =create_string_buffer(iec61850.ClientReportControlBlock_getRptId(iec61850ReportReference))
    ReportHandler(addr, rptRef,rptID, cbinst, None)
    #iec61850.ClientReportControlBlock_setTrgOps(iec61850ReportReference, iec61850.TRG_OPT_DATA_UPDATE | iec61850.TRG_OPT_DATA_CHANGED | iec61850.TRG_OPT_GI);
    iec61850.ClientReportControlBlock_setTrgOps(iec61850ReportReference, iec61850.TRG_OPT_DATA_CHANGED);
    iec61850.ClientReportControlBlock_setRptEna(iec61850ReportReference,True)
    error = iec61850.IedConnection_setRCBValues(iec61850ClientCon, iec61850ReportReference, iec61850.RCB_ELEMENT_RPT_ENA | iec61850.RCB_ELEMENT_TRG_OPS, True)
    print("Enabled.....................")


def DisableReport():
    global iec61850ClientCon,iec61850ReportReference,ReportHandler
    print("Disable1.....")
    iec61850.ClientReportControlBlock_setRptEna(iec61850ReportReference,False)
    error = iec61850.IedConnection_setRCBValues(iec61850ClientCon, iec61850ReportReference, iec61850.RCB_ELEMENT_RPT_ENA, True)
    #iec61850.IedConnection_uninstallReportHandler(iec61850ClientCon, iec61850.ClientReportControlBlock_getObjectReference(iec61850ReportReference))
    print("Disable2.....")
    iec61850.ClientReportControlBlock_destroy(iec61850ReportReference)

def CheckForReportData(valueToCompare, typeData):
    global mmsValue
    print("123..................")
    print(("CheckForReportData: "+ str(valueToCompare)))
    print((str(typeData)))
    print(mmsValue)
    if mmsValue is not None:
        if str(typeData) == 'BOOL':
            return iec61850.MmsValue_equals(iec61850.MmsValue_getElement(mmsValue,0),iec61850.MmsValue_newBoolean(True))
        elif str(typeData) == 'INT32':
            print((str(valueToCompare)))
            return iec61850.MmsValue_equals(iec61850.MmsValue_getElement(mmsValue,1),iec61850.MmsValue_newIntegerFromInt32(valueToCompare))
        elif str(typeData) == 'FLOAT':
            return iec61850.MmsValue_equals(iec61850.MmsValue_getElement(mmsValue,2),iec61850.MmsValue_newFloat(valueToCompare))
        else:
            return False


    else:
        return False

def dumpclean(obj):
    if type(obj) == dict:
        for k, v in list(obj.items()):
            if hasattr(v, '__iter__'):
                print (k)
                dumpclean(v)
            else:
                print(('%s : %s' % (k, v)))
    elif type(obj) == list:
        for v in obj:
            if hasattr(v, '__iter__'):
                dumpclean(v)
            else:
                print (v)
    else:
        print (obj)

def ReadXCBR1ModstVal(ip, port=102):
    ConnectTo61850Server(str(ip), 102)
    data=ReadInt32DataFrom61850Server("IED111LDev1/XCBR1.Mod.stVal", iec61850.IEC61850_FC_ST)
    DisconnectFrom61850Server()
    return data

def ReadXCBR1ChaMotEnastVal(ip, port=102):
    ConnectTo61850Server(str(ip), 102)
    data=ReadBooleanDataFrom61850Server("IED111LDev1/XCBR1.ChaMotEna.stVal", iec61850.IEC61850_FC_ST)
    DisconnectFrom61850Server()
    return data

def ReadGGIO3AnInMagf(ip, port=102):
    ConnectTo61850Server(str(ip), 102)
    data=ReadFloatDataFrom61850Server("IED111LDev1/GGIO3.AnIn.mag.f", iec61850.IEC61850_FC_MX)
    DisconnectFrom61850Server()
    return data

def ReadGGIO3AnInq(ip, port=102):
    ConnectTo61850Server(str(ip), 102)
    data=ReadQualityDataFrom61850Server("IED111LDev1/GGIO3.AnIn.q",iec61850.IEC61850_FC_MX)
    DisconnectFrom61850Server()
    return data

def ReadGGIO3AnInt(ip, port=102):
    ConnectTo61850Server(str(ip), 102)
    data=ReadTimeStampDataFrom61850Server("IED111LDev1/GGIO3.AnIn.t",iec61850.IEC61850_FC_MX)
    DisconnectFrom61850Server()
    return data

def CtrlDirectNormalSecurity_GGIO2_OpCntRs_Oper_ctlVal_5(ip, port=102):
    ConnectTo61850Server(str(ip), 102)
    DirectOperateInt32("IED111LDev1/GGIO2.OpCntRs", 5)
    DisconnectFrom61850Server()

def CtrlDirectNormalSecurity_XCBR1_Pos_Oper_ctlVal_true(ip, port=102):
    ConnectTo61850Server(str(ip), 102)
    DirectOperateBoolean("IED111LDev1/XCBR1.Pos", True)
    DisconnectFrom61850Server()

def CtrlSboNormalSecurity_GGIO1_SPCSO_Oper_ctlVal_true(ip, port=102):
    ConnectTo61850Server(str(ip), 102)
    SelectControl("IED111LDev1/GGIO1.SPCSO")
    DirectOperateBoolean("IED111LDev1/GGIO1.SPCSO", True)
    DisconnectFrom61850Server()

def CtrlDirectEnhancedSecurity_XCBR1_BlkCls_Oper_ctlVal_true(ip, port=102):
    ConnectTo61850Server(str(ip), 102)
    DirectOperateBoolean("IED111LDev1/XCBR1.BlkCls", True)
    DisconnectFrom61850Server()

def CtrlSboEnhancedSecurity_XCBR1_ChaMotEna_Oper_ctlVal_true(ip, port=102):
    ConnectTo61850Server(str(ip), 102)
    SelectWithValueBoolean("IED111LDev1/XCBR1.ChaMotEna", True)
    DisconnectFrom61850Server()

def CtrlSboEnhancedSecurity_GGIO2_Iscso_Oper_ctlVal_5(ip, port=102):
    ConnectTo61850Server(str(ip), 102)
    SelectWithValueInt32("IED111LDev1/GGIO2.ISCSO", 5)
    DisconnectFrom61850Server()

def enableBufferedReport(ip, port=102):
    ConnectTo61850Server(str(ip), 102)
    EnableReport("iedReportDatalDevice1/LLN0.BR.rcbBuf01")

def enableUnBufferedReport(ip, port=102):
    ConnectTo61850Server(str(ip), 102)
    EnableReport("iedReportDatalDevice1/LLN0.RP.rcbUnBuf01")

def disableEnabledReport():
    DisableReport()
    DisconnectFrom61850Server()

def main():
    try:
        ConnectTo61850Server('192.168.100.32', 102)

        #Read Operations
        #ReadFloatDataFrom61850Server("IEDControllDevice1/ATCC1.CtlV.mag.f",iec61850.IEC61850_FC_MX)
        #ReadTimeStampDataFrom61850Server("IEDControllDevice1/ATCC1.CtlV.t",iec61850.IEC61850_FC_MX)
        #ReadQualityDataFrom61850Server("IEDControllDevice1/ATCC1.CtlV.q",iec61850.IEC61850_FC_MX)

        #Direct Operate
        #DirectOperateInt32("IEDControllDevice1/ATCC1.TapPos",15)
        #DirectOperateBoolean("IEDControllDevice1/ATCC1.ParOp",True)

        #SBO
        #SelectControl("IEDControllDevice1/GGIO1.SPCSO1")
        #DirectOperateBoolean("IEDControllDevice1/GGIO1.SPCSO1",False)

        #SBOw
        #SelectWithValueInt32("IEDControllDevice1/GGIO1.ISCSO1",25)

        #Report
        #EnableReport("IEDControllDevice1/LLN0.RP.rcbGen401")
        #time.sleep(30)
        #DisableReport()

        DisconnectFrom61850Server()
    except KeyboardInterrupt as e:
        print((str(e)))
        DisconnectFrom61850Server()
        exit(0)


if __name__ == "__main__":
    main()
