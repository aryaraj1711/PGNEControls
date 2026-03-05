import os
import pdb
import sys
sys.path.append(".")
from testLinkTestSuiteCheckAndUpdate import testLinkTestSuiteCheckAndUpdate

server_url="http://192.168.100.245:8888/lib/api/xmlrpc/v1/xmlrpc.php"
access_key="060bc8da9f407e503bf0d3006937e3a7"
test_plan_id=39218
# build_name="MUT7"
# platform_id=21 #2310
# platform_id=37 #x86 20.04
# platform_id=43 #1251e
platform_id=36

def update_test_case_status(test_case_name,testedMUT,status,note):
    try:
        testlink_updater = testLinkTestSuiteCheckAndUpdate(server_url, access_key, test_plan_id, testedMUT, platform_id)
        if ((status != "PASS") and note == ""):
            print(f"\033[91mBUGID NOT SPECIFIED: {test_case_name}. Hence breaking...\033[0m")
            return
        testlink_updater.updateTestResult(test_case_name, status,note)
        print(f"Updated {test_case_name} with status {status}")
    except Exception as e:
        print(f"Failed to update {test_case_name} with status {status}: {e}", file=sys.stderr)

def update_status_from_txt_file(file_path):
    try:
        with open(file_path, 'r') as file:
            for line in file:
                # line = line.strip()
                if line:
                    fields = [field.strip() for field in line.split(',')]
                    print(fields)
                    if( fields[0]=="" or fields[1] == ""):
                        continue
                    Note = fields[3] if len(fields) > 3 else ""
                    print(Note)
                    update_test_case_status(fields[0], fields[1],fields[2],Note)
                    print(f"Updated {fields[0]} with status {fields[2]}")
    except Exception as e:
        print(f"Failed to process file {file_path}: {e}", file=sys.stderr)

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python update_testlink.py input.txt")
        sys.exit(1)
    update_status_from_txt_file(sys.argv[1])