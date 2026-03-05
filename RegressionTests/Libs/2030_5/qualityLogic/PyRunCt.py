# developed with python 3
import requests
import time
import sys
import os,inspect
from lxml import etree
# from requests_pkcs12 import get
# from requests_pkcs12 import post
from PYloadCT import *
import urllib3
import Global_Vars
from datetime import datetime
urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)

# **** Configuration *****
loop_count = 1                    #Loop count for running each test case. MUST HAVE AT LEAST 2 TEST CASES ENABELED
restart_between_suites = False    #Restart tester when transitioning to new suite
rmin = False                      #rmin will minimize the windows
HOST1 = "https://10.0.104.157:8444"   #Location of listener

testtype=''

dbname = ''
testname=''
testtxt=''


#Used to trigger DUT client reset and setup before test runs
#Reset code is embedded in PYloadCt.py
client_DUT_reset ="client_xxx_reset"

#Toggle comment for either the Direct DER or aggregator line for "suitex" to control expected client and server behavior
def setsuite():
    #Direct DER
    # suitex = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><SEP20ClientTestSuite><TestSuiteType>" + testtype + "</TestSuiteType><TestSuiteName>" + dbname + "</TestSuiteName><TestSuiteSettingsList><TestSuiteSettings><DeviceName>edev0</DeviceName><LFDI>94B92E00A5B71E540104F3FD61652A48B2E88F14</LFDI><SFDI>399226224740</SFDI><PIN>111115</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev1</DeviceName><LFDI>666c247154e3465ef1e89989c364f5b2ada67c12</LFDI><SFDI>274938119899</SFDI><PIN>211114</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev2</DeviceName><LFDI>778c247154e3465ef1e89989c364f5b2ada67c12</LFDI><SFDI>320907691733</SFDI><PIN>311113</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev3</DeviceName><LFDI>888c247154e3465ef1e89989c364f5b2ada67c12</LFDI><SFDI>366541719251</SFDI><PIN>411112</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev4</DeviceName><LFDI>998c247154e3465ef1e89989c364f5b2ada67c12</LFDI><SFDI>412175746779</SFDI><PIN>511111</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev5</DeviceName><LFDI>74B92E00A5B71E540104F3FD61652A48B2E88F14</LFDI><SFDI>313326878829</SFDI><PIN>611110</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings></TestSuiteSettingsList><TestCaseList><TestCase><TestName>" + testname + testtxt + "</TestName><TestEnabled>true</TestEnabled></TestCase></TestCaseList></SEP20ClientTestSuite>"
    suitex = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><SEP20ClientTestSuite><TestSuiteType>" + testtype + "</TestSuiteType><TestSuiteName>" + dbname + "</TestSuiteName><TestSuiteSettingsList><TestSuiteSettings><DeviceName>edev0</DeviceName><LFDI>FECDC901941A7A2AD07589CEC4A44837B5F44B61</LFDI><SFDI>683983872259</SFDI><PIN>130178</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev1</DeviceName><LFDI>666c247154e3465ef1e89989c364f5b2ada67c12</LFDI><SFDI>274938119899</SFDI><PIN>211114</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev2</DeviceName><LFDI>778c247154e3465ef1e89989c364f5b2ada67c12</LFDI><SFDI>320907691733</SFDI><PIN>311113</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev3</DeviceName><LFDI>888c247154e3465ef1e89989c364f5b2ada67c12</LFDI><SFDI>366541719251</SFDI><PIN>411112</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev4</DeviceName><LFDI>998c247154e3465ef1e89989c364f5b2ada67c12</LFDI><SFDI>412175746779</SFDI><PIN>511111</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev5</DeviceName><LFDI>74B92E00A5B71E540104F3FD61652A48B2E88F14</LFDI><SFDI>313326878829</SFDI><PIN>611110</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings></TestSuiteSettingsList><TestCaseList><TestCase><TestName>" + testname + testtxt + "</TestName><TestEnabled>true</TestEnabled></TestCase></TestCaseList></SEP20ClientTestSuite>"

    #Aggregator
    #suitex = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><SEP20ClientTestSuite><TestSuiteType>" + testtype + "</TestSuiteType><TestSuiteName>" + dbname + "</TestSuiteName><TestSuiteSettingsList><TestSuiteSettings><DeviceName>edev0</DeviceName><LFDI>94B92E00A5B71E540104F3FD61652A48B2E88F14</LFDI><SFDI>399226224740</SFDI><PIN>111115</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>true</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev1</DeviceName><LFDI>666c247154e3465ef1e89989c364f5b2ada67c12</LFDI><SFDI>274938119899</SFDI><PIN>211114</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev2</DeviceName><LFDI>778c247154e3465ef1e89989c364f5b2ada67c12</LFDI><SFDI>320907691733</SFDI><PIN>311113</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev3</DeviceName><LFDI>888c247154e3465ef1e89989c364f5b2ada67c12</LFDI><SFDI>366541719251</SFDI><PIN>411112</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev4</DeviceName><LFDI>998c247154e3465ef1e89989c364f5b2ada67c12</LFDI><SFDI>412175746779</SFDI><PIN>511111</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings><TestSuiteSettings><DeviceName>edev5</DeviceName><LFDI>74B92E00A5B71E540104F3FD61652A48B2E88F14</LFDI><SFDI>313326878829</SFDI><PIN>611110</PIN><DeviceCategory>33279</DeviceCategory><Aggregator>false</Aggregator></TestSuiteSettings></TestSuiteSettingsList><TestCaseList><TestCase><TestName>" + testname + testtxt + "</TestName><TestEnabled>true</TestEnabled></TestCase></TestCaseList></SEP20ClientTestSuite>"

    return suitex


#Initialize test case booleans
bcomm1, bcomm2, bcomm3, bcomm4A, bcomm4B, bcomm4C, bcomm4D, bcomm4E, bcomm4F, bcomm4G,  = (False,)*10
bcore1, bcore2, bcore3, bcore4, bcore5, bcore6, bcore9, bcore10, bcore11, bcore12, bcore13, bcore14, bcore18, bcore19, bcore21, bcore22, bcore23 = (False,)*17
bbasic1, bbasic2, bbasic3, bbasic4, bbasic5, bbasic6, bbasic7, bbasic8, bbasic9, bbasic10, bbasic11, bbasic12, bbasic13, bbasic14, bbasic15, bbasic16, bbasic17, bbasic18, bbasic19, bbasic20, bbasic21, bbasic22, bbasic23, bbasic24, bbasic25, bbasic26, bbasic27, bbasic28, bbasic29 = (False,)*29
butil1, butil2, butil3, butil4 = (False,)*4
bagg1, bagg2, bagg3, bagg4, bagg5, bagg6, bagg7, bagg8, bagg9, bagg10, bagg11, bagg12 = (False,)*12
berr1, berr2 = (False,)*2
bmaint1, bmaint3, bmaint4, bmaint5, bmaint6 = (False,)*5

# Start**** Generic set of all tests *****
# Note that these are just boolean flags that control whether execution happens for a given test case
# automated testing of comm-001 not supported at this time

#bcomm2 = True
#bcomm3 = True
#bcomm4A = True
#bcomm4B = True
#bcomm4C = True
#bcomm4D = True
#bcomm4E = True
#bcomm4F = True
#bcomm4G = True

#bcore1 = True
#bcore2 = True
#bcore3 = True
#bcore4 = True
#bcore5 = True
# bcore9 = True
#bcore10 = True
#bcore11 = True
#bcore12 = True
#bcore13 = True
#bcore14 = True
#bcore18 = True
#bcore19 = True
#bcore21 = True
#bcore22 = True
#bcore23 = True

bbasic1 = True
#bbasic2 = True
#bbasic3 = True
#bbasic4 = True
#bbasic5 = True
#bbasic6 = True
#bbasic7 = True
#bbasic8 = True
#bbasic9 = True
#bbasic10 = True
#bbasic11 = True
#bbasic12 = True
#bbasic13 = True
#bbasic14 = True
#bbasic15 = True
#bbasic16 = True
#bbasic17 = True
#bbasic18 = True
#bbasic19 = True
#bbasic20 = True
#bbasic21 = True
#bbasic22 = True
#bbasic23 = True
#bbasic24 = True
#bbasic25 = True
#bbasic26 = True
#bbasic27 = True
#bbasic28 = True
#bbasic29 = True

#butil1 = True
#butil2 = True
#butil3 = True
#butil4 = True

#bagg1 = True
#bagg2 = True
#bagg3 = True
#bagg4 = True
#bagg5 = True
#bagg6 = True
#bagg7 = True
#bagg8 = True
#bagg9 = True
#bagg10 = True
#bagg11 = True
#bagg12 = True

#berr1 = True
#berr2 = True

#bmaint1 = True
#bmaint3 = True
#bmaint4 = True
#bmaint5 = True

# End**** Generic set of all tests *****
def startQualityLogicTest(HOST,config=None):

    #Results directory path
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    Global_Vars.results_directory_name = path+'/../../../TestFiles/common/2030.5/qualityLogic/results/logs_' + datetime.now().strftime('%Y-%m-%d_%H_%M_%S')
    print(Global_Vars.results_directory_name, file=sys.stderr)
    if not os.path.exists(Global_Vars.results_directory_name):
        os.makedirs(Global_Vars.results_directory_name)
    global testtype
    global dbname
    global testname
    global testtxt
    testtype = "COMM"
    dbname = "COMMdb"

    #Automated testing of Comm-001 not supported at this time

    if ((bcomm2 or bcomm3 or bcomm4A or bcomm4B or bcomm4C or bcomm4D or bcomm4E or bcomm4F or bcomm4G) and restart_between_suites):
        response = requests.get(HOST + "/clienttester/restart", verify=False)
        print((response.content))

        #allow for restart
        time.sleep(5)
        if rmin:
            response = requests.get(HOST + "/clienttester/min", verify=False)
            print((response.content))
        else:
            response = requests.get(HOST + "/clienttester/norm", verify=False)
            print((response.content))

    if bcomm2:
        fullname = "COMM-002-Client - Basic Discovery (Out of Band) Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcomm3:
        fullname = "COMM-003-Client - Basic Security Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcomm4A:
        fullname = "COMM-004A-Client - Advanced Security Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcomm4B:
        fullname = "COMM-004B-Client - Advanced Security Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcomm4C:
        fullname = "COMM-004C-Client - Advanced Security Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcomm4D:
        fullname = "COMM-004D-Client - Advanced Security Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcomm4E:
        fullname = "COMM-004E-Client - Advanced Security Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcomm4F:
        fullname = "COMM-004F-Client - Advanced Security Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcomm4G:
        fullname = "COMM-004G-Client - Advanced Security Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if (bcore1 or bcore2 or bcore3 or bcore4 or bcore5 or bcore6 or bcore9 or bcore10 or bcore11 or bcore12 or bcore13 or bcore14 or bcore18 or bcore19 or bcore21 or bcore22 or bcore23) and restart_between_suites:
        response = requests.get(HOST + "/clienttester/restart", verify=False)
        print((response.content))

        #allow for restart
        time.sleep(5)
        if rmin:
            response = requests.get(HOST + "/clienttester/min", verify=False)
            print((response.content))
        else:
            response = requests.get(HOST + "/clienttester/norm", verify=False)
            print((response.content))


    testtype = "CORE"
    dbname = "COREdb"

    if bcore1:
        fullname = "CORE-001-Client - HTTP Header Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore2:
        fullname = "CORE-002-Client - HTTP Response Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore3:
        fullname = "CORE-003-Client - Polling Interaction Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore4:
        fullname = "CORE-004-Client - List Handling Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore5:
        fullname = "CORE-005-Client - Basic Time Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore6:
        fullname = "CORE-006-Client - Advanced Time Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore9:
        fullname = "CORE-009-Client - Advanced End Device Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore10:
        fullname = "CORE-010-Client - Function Set Assignments Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore11:
        fullname = "CORE-011-Client - Advanced Function Set Assignments Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore12:
        fullname = "CORE-012-Client - Basic DER Program/Control Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore13:
        fullname = "CORE-013-Client - Advanced DER Program/Control Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore14:
        fullname = "CORE-014-Client - Basic DER Settings Test (Power Generating)"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore18:
        fullname = "CORE-018-Client - Basic Subscription Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore19:
        fullname = "CORE-019-Client - Advanced Subscription Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore21:
        fullname = "CORE-021-Client - Randomized Events Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore22:
        fullname = "CORE-022-Client - Responses Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bcore23:
        fullname = "CORE-023-Client - Superseding Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if (bbasic1 or bbasic2 or bbasic3 or bbasic4 or bbasic5 or bbasic6 or bbasic7 or bbasic8 or bbasic9 or bbasic10 or bbasic11 or bbasic12 or bbasic13 or bbasic14 or bbasic15 or bbasic16 or bbasic17 or bbasic18 or bbasic19 or bbasic20 or bbasic21 or bbasic22 or bbasic23 or bbasic24 or bbasic25 or bbasic26 or bbasic27 or bbasic28 or bbasic29) and restart_between_suites:
        response = requests.get(HOST + "/clienttester/restart", verify=False)
        print((response.content))

        #allow for restart
        time.sleep(5)
        if rmin:
            response = requests.get(HOST + "/clienttester/min", verify=False)
            print((response.content))
        else:
            response = requests.get(HOST + "/clienttester/norm", verify=False)
            print((response.content))

    testtype = "BASIC"
    dbname = "BASICdb"

    if bbasic1:
        fullname = "BASIC-001-Client - DER Identification"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic2:
        fullname = "BASIC-002-Client - Basic Group Mgt"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic3:
        fullname = "BASIC-003-Client - Adv Group Mgt"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic4:
        fullname = "BASIC-004-Client - Low/High Voltage RideThrough"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic5:
        fullname = "BASIC-005-Client - Low/High Frequency RideThrough"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic6:
        fullname = "BASIC-006-Client - Dynamic VoltVar"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic7:
        fullname = "BASIC-007-Client - Ramp Rate"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic8:
        fullname = "BASIC-008-Client - Fixed PF"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic9:
        fullname = "BASIC-009-Client - Connect/Energize"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic10:
        fullname = "BASIC-010-Client - Limit Max Active Power"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic11:
        fullname = "BASIC-011-Client - Volt Watt"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic12:
        fullname = "BASIC-012-Client - Freq Watt"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic13:
        fullname = "BASIC-013-Client - Set Active Power - % of Max Power"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic14:
        fullname = "BASIC-014-Client - Set Active Power - Watts"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic15:
        fullname = "BASIC-015-Client - Adv. Inverter Control"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic16:
        fullname = "BASIC-016-Client - Event 2 DERP, 2 DDERC, 0 DERC"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic17:
        fullname = "BASIC-017-Client - Event 1 DERP, 0 DDERC, 1 DERC"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic18:
        fullname = "BASIC-018-Client - Event 1 DERP, 1 DDERC, 1 DERC"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic19:
        fullname = "BASIC-019-Client - Event 1 DERP, 1 DDERC, 2 DERC"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic20:
        fullname = "BASIC-020-Client - Event 2 DERP, 2 DDERC, 2 DERC"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic21:
        fullname = "BASIC-021-Client - Event 2 DERP, 2 DDERC, 2 DERC 2 Overlap Similar, Before Start SY"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic22:
        fullname = "BASIC-022-Client - Event 2 DERP, 2 DDERC, 2 DERC 2 Overlap Similar, Before Start SP"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic23:
        fullname = "BASIC-023-Client - Event 2 DERP, 2 DDERC, 2 DERC 2 Overlap Similar, Before Start SY"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic24:
        fullname = "BASIC-024-Client - Event 2 DERP, 2 DDERC, 2 DERC 2 Overlap Indep, Before Start SY"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic25:
        fullname = "BASIC-025-Client - Event 2 DERP, 2 DDERC, 2 DERC 2 Overlap Indep, Before Start SP"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic26:
        fullname = "BASIC-026-Client - Event 2 DERP, 2 DDERC, 2 DERC 2 Overlap Indep, After Start SY"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic27:
        fullname = "BASIC-027-Client - Alarms"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic28:
        fullname = "BASIC-028-Client - Inverter Status"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bbasic29:
        fullname = "BASIC-029-Client - Inverter Meter Reading"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if (butil1 or butil2 or butil3 or butil4) and restart_between_suites:
        response = requests.get(HOST + "/clienttester/restart", verify=False)
        print((response.content))

        #allow for restart
        time.sleep(5)
        if rmin:
            response = requests.get(HOST + "/clienttester/min", verify=False)
            print((response.content))
        else:
            response = requests.get(HOST + "/clienttester/norm", verify=False)
            print((response.content))


    testtype = "UTIL"
    dbname = "UTILdb"

    if butil1:
        fullname = "UTIL-001-Client - Utility Startup Group Assignments"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if butil2:
        fullname = "UTIL-002-Client - Utility Commissioning"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if butil3:
        fullname = "UTIL-003-Client - Utility Group Assignments Retrieval"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if butil4:
        fullname = "UTIL-004-Client - Utility DER Retrieval"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if (bagg1 or bagg2 or bagg3 or bagg4 or bagg5 or bagg6 or bagg7 or bagg8 or bagg9 or bagg10 or bagg11 or bagg12) and restart_between_suites:
        response = requests.get(HOST + "/clienttester/restart", verify=False)
        print((response.content))

        #allow for restart
        time.sleep(5)
        if rmin:
            response = requests.get(HOST + "/clienttester/min", verify=False)
            print((response.content))
        else:
            response = requests.get(HOST + "/clienttester/norm", verify=False)
            print((response.content))

    testtype = "AGG"
    dbname = "AGGdb"

    if bagg1:
        fullname = "AGG-001-Client - Aggregator Operation Subscription"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bagg2:
        fullname = "AGG-002-Client - Event 2 DERP, 2 DDERC, 0 DERC"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bagg3:
        fullname = "AGG-003-Client - Event 1 DERP, 0 DDERC, 1 DERC"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bagg4:
        fullname = "AGG-004-Client - Event 1 DERP, 1 DDERC, 1 DERC"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bagg5:
        fullname = "AGG-005-Client - Event 1 DERP, 1 DDERC, 2 DERC"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bagg6:
        fullname = "AGG-006-Client - Event 2 DERP, 2 DDERC, 2 DERC"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bagg7:
        fullname = "AGG-007-Client - Event 2 DERP, 2 DDERC, 2 DERC, Overlap Similar, Before Start SY"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bagg8:
        fullname = "AGG-008-Client - Event 2 DERP, 2 DDERC, 2 DERC, Overlap Similar, Before Start TFA"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bagg9:
        fullname = "AGG-009-Client - Event 2 DERP, 2 DDERC, 2 DERC, Overlap Similar, After Start SY"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bagg10:
        fullname = "AGG-010-Client - Event 2 DERP, 2 DDERC, 2 DERC, Overlap Indep, Before Start SY"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bagg11:
        fullname = "AGG-011-Client - Event 2 DERP, 2 DDERC, 2 DERC, Overlap Indep, Before Start TFA"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bagg12:
        fullname = "AGG-012-Client - Event 2 DERP, 2 DDERC, 2 DERC, Overlap Indep, After Start SY"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if (berr1 or berr2) and restart_between_suites:
        response = requests.get(HOST + "/clienttester/restart", verify=False)
        print((response.content))

        #allow for restart
        time.sleep(5)
        if rmin:
            response = requests.get(HOST + "/clienttester/min", verify=False)
            print((response.content))
        else:
            response = requests.get(HOST + "/clienttester/norm", verify=False)
            print((response.content))

    testtype = "ERR"
    dbname = "ERRdb"

    if berr1:
        fullname = "ERR-001-Client - Error Scenario 1"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if berr2:
        fullname = "ERR-002-Client - Error Scenario 2"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if (bmaint1 or bmaint3 or bmaint4 or bmaint5 or bmaint6) and restart_between_suites:
        response = requests.get(HOST + "/clienttester/restart", verify=False)
        print((response.content))

        #allow for restart
        time.sleep(5)
        if rmin:
            response = requests.get(HOST + "/clienttester/min", verify=False)
            print((response.content))
        else:
            response = requests.get(HOST + "/clienttester/norm", verify=False)
            print((response.content))

    testtype = "MAINT"
    dbname = "MAINTdb"

    if bmaint1:
        fullname = "MAINT-001-Client - Inverter Maintenance (Out-Of-Band) Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))

        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bmaint3:
        fullname = "MAINT-003-Client - Group Maintenance Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))
        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bmaint4:
        fullname = "MAINT-004-Client - Maintenance of Controls Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))
        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bmaint5:
        fullname = "MAINT-005-Client - Maintenance of Programs Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))
        runclient(HOST, testname, testtxt, suite, client_DUT_reset)

    if bmaint6:
        fullname = "MAINT-006-Client - Maintenance of Subscriptions Test"
        i = fullname.find(" ")
        testname = fullname[0:i]
        testtxt = fullname[i:]
        suite = setsuite()
        print(("Starting " + testname + testtxt))
        runclient(HOST, testname, testtxt, suite, client_DUT_reset)


def SetupSuite(HOST,testname, config):
    return loadSuite(HOST, testname, config)

def StartSuite(HOST,testname):
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    Global_Vars.results_directory_name = path+'/../../../TestFiles/common/2030.5/qualityLogic/results/logs_' + datetime.now().strftime('%Y-%m-%d_%H_%M_%S')
    print(Global_Vars.results_directory_name, file=sys.stderr)
    if not os.path.exists(Global_Vars.results_directory_name):
        os.makedirs(Global_Vars.results_directory_name)
    return runSuite(HOST, testname)

def getTestStatus(HOST):
    return checkStatus(HOST)

def getQualityLogicTestLogs(HOST,testname):
    return getLogs(HOST,testname)

def getTestResult(HOST,testname):
    return getResult(HOST,testname)
