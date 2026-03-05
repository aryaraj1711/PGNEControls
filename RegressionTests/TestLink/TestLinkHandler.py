#! /usr/bin/python
# -*- coding: UTF-8 -*-



from testlink import TestlinkAPIClient, TestLinkHelper, TestGenReporter
from testlink.testlinkerrors import TLResponseError,TLConnectionError,TLResponseError
import sys, os.path, csv
from platform import python_version
# from UpdateTetscaseStatus import skipped_entries
MANUAL = 1
AUTOMATED = 2
READFORREVIEW=2
REWORK=4
HIGH=3
MEDIUM=2
LOW=1
skipped_entries=[]
results=[]

class testLinkTestSuite():
    # SERVER_URL = "http://192.168.100.61:8888/lib/api/xmlrpc/v1/xmlrpc.php"
    # SERVER_DEVKEY = "64716891504e4b54fb11187c86f9cc9e"
    server_url="http://192.168.100.245:8888/lib/api/xmlrpc/v1/xmlrpc.php"
    access_key="060bc8da9f407e503bf0d3006937e3a7"
    TEST_USERNAME = "user"
    TESTPLAN_ID = 15740
    TESTPROJECT_NAME = "Syncconnect"
    TESTBUILD_NAME = "MUT5"
    TEST_PLATFORM_ID  = 15
    PASS_STRING = "PASS"
    TESTSUITE_ID= 18603
    Known_Platforms = {"DEFAULT":37}

    def __init__(self,info,TestPlanId):
        self.SERVER_URL = testLinkTestSuite.server_url
        self.SERVER_DEVKEY = testLinkTestSuite.access_key
        self.TESTPLAN_ID = TestPlanId
        self.TCNAME = info[0]
        try:
            if info[1] is None:
                raise ValueError("platform is None")
            self.TEST_PLATFORM_ID = testLinkTestSuite.Known_Platforms[info[1].upper()]
        except KeyError:
            print(f"Error: '{info[1]}' is not a known platform. Using default platform.")
            self.TEST_PLATFORM_ID = testLinkTestSuite.Known_Platforms["DEFAULT"]
        except ValueError:
            print(f"Error: '{info[1]}' is not a known platform. Using default platform.")
            self.TEST_PLATFORM_ID = testLinkTestSuite.Known_Platforms["DEFAULT"]
        self.TESTBUILD_NAME = info[2]
        self.STATUS = info[3]
        self.NOTE = info[4]
        self.tl_helper = TestLinkHelper(server_url=self.SERVER_URL, devkey=self.SERVER_DEVKEY)
        self.myTestLink = self.tl_helper.connect(TestlinkAPIClient)

    def addTestCase(self, name):
        print("Entering AddTestCase")
        testProject = self.myTestLink.getTestProjectByName(self.TESTPROJECT_NAME)
        print(("testProject",testProject))
        self.myTestLink.initStep(name, name, AUTOMATED)
        newTestCase = self.myTestLink.createTestCase(name, self.TESTSUITE_ID, testProject['id'], self.TEST_USERNAME, name)
        print(("newTestCase",newTestCase))
        testCase = self.myTestLink.getTestCase(testcaseid=(newTestCase)[0]['id'])
        response = self.myTestLink.addTestCaseToTestPlan(testProject['id'], self.TESTPLAN_ID,
                    (testCase)[0]['full_tc_external_id'], 1, platformid=self.TEST_PLATFORM_ID)
        print(("response",response))
        return testCase
    

    def updateTestResult(self):
        try:
            testDetails = self.myTestLink.getTestCaseIDByName(testcasename = self.TCNAME)
            if self.STATUS == self.PASS_STRING :
                newResult = self.myTestLink.reportTCResult(testDetails[0]['id'], self.TESTPLAN_ID, self.TESTBUILD_NAME, 'p', '', platformid=self.TEST_PLATFORM_ID)
            else:
                newResult = self.myTestLink.reportTCResult(testDetails[0]['id'], self.TESTPLAN_ID, self.TESTBUILD_NAME, 'f', self.NOTE, platformid=self.TEST_PLATFORM_ID)
            print(("newResult",newResult))
        except TLResponseError:
            skipped_entries.append(self.TCNAME,"TLS response error")
        except TLResponseError:
            skipped_entries.append(self.TCNAME,"TLResponseError error")
        except TLConnectionError:
            skipped_entries.append(self.TCNAME,"Connection error")

