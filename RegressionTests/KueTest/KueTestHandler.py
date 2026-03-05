#! /usr/bin/python
# -*- coding: UTF-8 -*-

import requests
import json
from datetime import datetime

class KueTestSuiteCheckAndUpdate():
    """
    A class to update test execution results to a server endpoint.
    """
    # --- Default Configuration ---
    # The URL is already set to use HTTPS for a secure connection.
    SERVER_URL = "https://192.168.100.214:8000/push-execution/"
    SERVER_TOKEN = "50ca6edd46fbc65ddd6d645ecfef3be8d66cfb7e2f6bc21bc7f2d79a2623e76a"
    TESTPLAN_NAME = "default_plan"
    TESTBUILD_NAME = "default_build"
    TEST_PLATFORM  = "default_platform"
    PASS_STRING = "PASS"

    def __init__(self, server_url=None, access_key=None, test_plan_name=None, test_build_name=None, test_platform=None, story_id=""):
        """
        Initializes the test suite updater.
        Uses class defaults if specific values are not provided.
        """
        self.server_url = server_url or self.SERVER_URL
        self.server_token = access_key or self.SERVER_TOKEN
        self.test_plan_name = test_plan_name or self.TESTPLAN_NAME
        self.test_build_name = test_build_name or self.TESTBUILD_NAME
        self.test_platform = test_platform or self.TEST_PLATFORM
        self.story_id = story_id
        print(f"KueTest updater initialized for plan: '{self.test_plan_name}' on URL: '{self.server_url}'")

    def updateKueTest(self, test_case_name, test_result):
        """
        Sends the result of a single test case to the server.

        Args:
            test_case_name (str): The name of the test case.
            test_result (str): The result of the test (e.g., "PASS" or "FAIL").
        """
        # Determine the result string based on the input
        result_status = "PASSED" if test_result == self.PASS_STRING else "FAILED"

        # Construct the base JSON payload
        payload = {
            "test_plan_name": self.test_plan_name,
            "test_case_name": test_case_name,
            "platform": self.test_platform,
            "build": self.test_build_name,
            "result": result_status,
        }

        # Add the story_id to the payload only if it has a value
        if self.story_id:
            payload["story_id"] = self.story_id

        # Set the headers for the request, including content type and authorization.
        # This uses 'Bearer' which is the required scheme based on the 401 error.
        headers = {
            'Content-Type': 'application/json',
            'Authorization': f'Bearer {self.server_token}'
        }

        print("\n" + "="*50)
        print(f"Attempting to update test case: '{test_case_name}'")
        print(f"Sending POST request to: {self.server_url}")
        print(f"Payload: {json.dumps(payload, indent=2)}")
        print("="*50)

        try:
            # Send the POST request, disabling SSL verification for local/self-signed certs
            response = requests.post(self.server_url, headers=headers, json=payload, verify=False, timeout=10)

            # Raise an exception for bad responses (4xx or 5xx)
            response.raise_for_status()

            print("\n--- Request Successful ---")
            print(f"Status Code: {response.status_code}")
            try:
                # Attempt to print the JSON response from the server
                print("Response JSON:")
                print(json.dumps(response.json(), indent=2))
            except json.JSONDecodeError:
                # If the response isn't JSON, print it as plain text
                print("Response Text:")
                print(response.text)
            return True

        except requests.exceptions.HTTPError as http_err:
            print(f"\n--- HTTP Error Occurred ---")
            print(f"Error: {http_err}")
            print(f"Status Code: {http_err.response.status_code}")
            print(f"Response Body: {http_err.response.text}")
        except requests.exceptions.ConnectionError as conn_err:
            print(f"\n--- Connection Error Occurred ---")
            print(f"Error: {conn_err}")
            print("Could not connect to the server. Please check the URL and your network connection.")
        except requests.exceptions.Timeout as timeout_err:
            print(f"\n--- Timeout Error Occurred ---")
            print(f"Error: {timeout_err}")
            print("The request timed out.")
        except requests.exceptions.RequestException as err:
            print(f"\n--- An Unexpected Error Occurred ---")
            print(f"Error: {err}")

        return False


# if __name__ == "__main__":
#     # This is an example of how to use the class.
#     # To run this, you need to install the requests library:
#     # pip install requests

#     print("--- Starting Test Execution Update ---")

#     # Initialize the updater with your specific details
#     kue_updater = KueTestSuiteCheckAndUpdate(
#         test_plan_name="fake_plan",
#         test_build_name="abcdef",
#         test_platform="X86",
#         #story_id="581"
#     )

#     # Example 1: Update a passing test
#     kue_updater.updateKueTest(
#         test_case_name="OcspMode-GetTime&TimeZoneWithoutPermission",
#         test_result="PASS"
#     )

#     # Example 2: Update a failing test
#     kue_updater.updateKueTest(
#         test_case_name="DccpAction-UpgradeKioeDevice-KIOE2300-M3toKIOE2400-M2",
#         test_result="FAIL" # Anything other than "PASS" will be marked as FAILED
#     )

#     print("\n--- Test Execution Update Finished ---")
