#! /usr/bin/python
# -*- coding: UTF-8 -*-



from testlink import TestlinkAPIClient, TestLinkHelper, TestGenReporter
from testlink.testlinkerrors import TLResponseError
import sys, os.path, csv
from platform import python_version

SERVER_URL = "http://192.168.100.245:8888/lib/api/xmlrpc/v1/xmlrpc.php"
SERVER_DEVKEY = "64716891504e4b54fb11187c86f9cc9e"
TEST_USERNAME = "user"
TESTPLAN_ID = 10460
TESTBUILD_NAME = "MUT1"
TEST_PLATFORM_ID  = 0

INPUT_FILE = "DNPtoDNP_Conv_Result.csv"
TESTCASE_START_ROW = 1
TESTCASE_COL_NUMBER = 1
TESTCASE_RESULT_COL_NUMBER = 9
TESTCASE_NOTES_COL_NUMBER =  -1
PASS_STRING = "Passed"

tl_helper = TestLinkHelper(server_url=SERVER_URL, devkey=SERVER_DEVKEY)
myTestLink = tl_helper.connect(TestlinkAPIClient)

with open(INPUT_FILE) as csv_file:
    csv_reader = csv.reader(csv_file, delimiter=',')
    line_count = 0
    for row in csv_reader:
        if line_count >= TESTCASE_START_ROW:
            print(row[TESTCASE_COL_NUMBER])
            testDetails = myTestLink.getTestCaseIDByName(testcasename = row[TESTCASE_COL_NUMBER])
            if row[TESTCASE_RESULT_COL_NUMBER] == PASS_STRING :
                newResult = myTestLink.reportTCResult(testDetails[0]['id'], TESTPLAN_ID, TESTBUILD_NAME, 'p','',platformid=TEST_PLATFORM_ID)
            else:
                newResult = myTestLink.reportTCResult(testDetails[0]['id'], TESTPLAN_ID, TESTBUILD_NAME, 'f','',platformid=TEST_PLATFORM_ID)
            line_count += 1
        else:
            line_count += 1
            continue
