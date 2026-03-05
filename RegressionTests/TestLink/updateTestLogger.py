import os
import sys
sys.path.append(".")
from testLinkTestSuiteCheckAndUpdate import testLinkTestSuiteCheckAndUpdate

project_root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.append(project_root)

from KueTest.KueTestHandler import KueTestSuiteCheckAndUpdate

class updateTestLogger:
    ROBOT_LISTENER_API_VERSION = 2
    buf = ""

    def __init__(self,server_url,TestlinkAccessKey,TestPlanId,TestBuildName,TestPlatformId,StoryId = ""):
        print("Starting Keyword logging.")
        print(server_url,file=sys.stderr)
        #self.testlinkUpdater = testLinkTestSuiteCheckAndUpdate(server_url,TestlinkAccessKey,TestPlanId,TestBuildName,TestPlatformId);
        self.KueTestUpdater = KueTestSuiteCheckAndUpdate(server_url,TestlinkAccessKey,TestPlanId,TestBuildName,TestPlatformId,StoryId)

    def start_test(self, name, attrs):
        self.buf = "Starting test. "+ str(attrs['longname']) + '\n'
        print(self.buf, file=sys.stderr)

    def end_test(self,name, attrs):
        self.buf = "name : "+ str(name) + '\n'
        self.buf += "longname : "+ str(attrs['longname']) + '\n'
        self.buf += "doc : "+ str(attrs['doc']) + '\n'
        self.buf += "status : "+ str(attrs['status']) + '\n'
        self.buf += "message : "+ str(attrs['message']) + '\n'
        # self.testlinkUpdater.updateTestResult(str(name), str(attrs['status']))
        self.KueTestUpdater.updateKueTest(str(name), str(attrs['status']))
        print(self.buf, file=sys.stderr)
