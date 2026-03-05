import os
import sys

indent = 0
class LogKeywords:
    ROBOT_LISTENER_API_VERSION = 2
    buf = ""

    def __init__(self):
        print("Starting Keyword logging.")

    def start_suite(self, name, attrs):
        self.test_count = len(attrs['tests'])

    def start_keyword(self, name, attrs):
        global indent
        if self.test_count != 0:
            msg = (indent*"   ")+ "Keyword: "+ str(attrs['kwname']) + " " +str(attrs['args']) + '\n'
            self.buf= self.buf + msg
            indent = indent + 1
            print(msg, file=sys.stderr)

    def end_keyword(self, name, attrs):
        global indent
        if self.test_count != 0:
            indent = indent - 1
            msg = (indent*"   ")+ "Status : "+ str(attrs['status']) + "  Time: "+ str(attrs['elapsedtime'])+"ms" + '\n'
            self.buf= self.buf + msg
            print(msg, file=sys.stderr)

    def start_test(self, name, attrs):
        global indent
        if self.test_count != 0:
            self.buf = "Starting test. "+ str(attrs['longname']) + '\n'

    def end_test(self,name, attrs):
        if self.test_count != 0:
            if attrs['status']=="FAIL":
                print(self.buf, file=sys.stderr)
            self.buf = ""

    def log_message(self,message):
        msg= (indent*"   ")+ message['level']+": "+ message['message'] + "@ "+ message['timestamp']
        print(msg, file=sys.stderr)
