#! /usr/bin/python
# -*- coding: UTF-8 -*-



from testlink import TestlinkAPIClient, TestLinkHelper, TestGenReporter
from testlink.testlinkerrors import TLResponseError
import sys, os.path, csv
from platform import python_version

MANUAL = 1
AUTOMATED = 2
READFORREVIEW=2
REWORK=4
HIGH=3
MEDIUM=2
LOW=1

class testLinkTestSuiteCheckAndUpdate():
    SERVER_URL = "http://192.168.100.61:8888/lib/api/xmlrpc/v1/xmlrpc.php"
    SERVER_DEVKEY = "64716891504e4b54fb11187c86f9cc9e"
    TEST_USERNAME = "user"
    TESTPLAN_ID = 15740
    TESTPROJECT_NAME = "Syncconnect"
    TESTBUILD_NAME = "MUT5"
    TEST_PLATFORM_ID  = 15
    PASS_STRING = "PASS"
    TESTSUITE_ID= 18603

    def __init__(self,server_url,TestlinkAccessKey,TestPlanId,TestBuildName,TestPlatformId):
        self.SERVER_URL = server_url
        print((self.SERVER_URL))
        self.SERVER_DEVKEY = TestlinkAccessKey
        self.TESTPLAN_ID = TestPlanId
        self.TESTBUILD_NAME = TestBuildName
        self.TEST_PLATFORM_ID = TestPlatformId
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

    def updateTestResult(self,testName, testResult,testnote):
        try:
            testDetails = self.myTestLink.getTestCaseIDByName(testcasename = testName)
        except TLResponseError:
            self.addTestCase(testName)
            testDetails = self.myTestLink.getTestCaseIDByName(testcasename = testName)
            print(("testDetails",testDetails))

        if testResult == self.PASS_STRING :
            newResult = self.myTestLink.reportTCResult(testDetails[0]['id'], self.TESTPLAN_ID, self.TESTBUILD_NAME, 'p', '', platformid=self.TEST_PLATFORM_ID)
        else:
            newResult = self.myTestLink.reportTCResult(testDetails[0]['id'], self.TESTPLAN_ID, self.TESTBUILD_NAME, 'f', testnote, platformid=self.TEST_PLATFORM_ID)
        print(("newResult",newResult))
