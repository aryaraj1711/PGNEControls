import ezodf
import pdb
import os
import sys
sys.path.append(".")
from TestLinkHandler import testLinkTestSuite,skipped_entries,results

def parse_ods(file_path):
    try:
        # Attempt to open the document
        doc = ezodf.opendoc(file_path)
        # Iterate through each sheet in the document
        for sheet in doc.sheets:
            print(f'Started Parsing Of Sheet: {sheet.name}')
            
            # Get the title row (assuming it's the first row)
            title_row = list(sheet.rows())[0]  # Call the method and convert rows to a list
            title_indexes = {cell.value.strip(): idx for idx, cell in enumerate(title_row) if cell.value}  # Strip whitespace

            # Get the indexes of the desired columns
            test_mut_idx = title_indexes.get("Tested MUT")
            status_idx = title_indexes.get("Status")
            bugid_idx = title_indexes.get("Note")
            TestName_idx = title_indexes.get("Test Name")
            Pltform_idx = title_indexes.get("Tested Platforms")

            # Ensure the columns exist
            if test_mut_idx is None or status_idx is None:
                print(f"One or more columns are missing in sheet: {sheet.name}")
                continue

            # Iterate through each row, starting from the second row
            for row in list(sheet.rows())[1:]:  # Call the method and convert rows to a list
                # Extract values from the specified columns
                tc_name = row[TestName_idx].value
                if tc_name is None:
                    continue #skipping null rows
                Pltform = row[Pltform_idx].value
                test_mut_value = row[test_mut_idx].value
                status_value = row[status_idx].value
                note = row[bugid_idx].value
                if test_mut_value is not None and status_value is not None:
                    results.append((tc_name,Pltform,test_mut_value,status_value,note))
                else:
                    skipped_entries.append((tc_name, "Missing required field. Tested MUT or Status"))
                print(f'TestCase: {tc_name} ,Platform :{Pltform}, Test MUT: {test_mut_value}, Status: {status_value}, BugID: {note}')
            
            print(f'Finished Parsing Of Sheet: {sheet.name}')
    except FileNotFoundError:
        print(f"Error: The file '{file_path}' was not found.")
    except OSError as e:
        print(f"OS error occurred while trying to open the file: {e}")
    except ValueError as e:
        print(f"Invalid file format: {e}")
    except Exception as e:  # Catch all other exceptions
        print(f"An unexpected error occurred: {e}")



def update_tc_status(tetsplan):
    for entry in results:
        try:
            testlink_updater = testLinkTestSuite(entry,tetsplan)
            if ((testlink_updater.STATUS != testlink_updater.PASS_STRING ) and testlink_updater.NOTE is None):
                print(f"\033[91mBUGID NOT SPECIFIED: {testlink_updater.TCNAME}. Hence breaking...\033[0m")
                skipped_entries.append((testlink_updater.TCNAME, "Note mentioning bug ID not added in TC doc")) 
                return
            testlink_updater.updateTestResult()
            print(f"Updated {testlink_updater.TCNAME} with status as \"{testlink_updater.STATUS}\"")
        except Exception as e:
            print(e)
            skipped_entries.append((testlink_updater.TCNAME, "Test Case Name Is Not In The TestPlan.Please add and Try again"))
            print(f"Failed to update {testlink_updater.TCNAME} with status {testlink_updater.STATUS}: {e}")



if __name__ == "__main__":
    if len(sys.argv) != 3:
        print("Usage: python update_testlink.py input.ods tetsplanid") #review arhument tetsplan id
        sys.exit(1)
    parse_ods(sys.argv[1])
    # print(results)
    update_tc_status(sys.argv[2])
    print("Error Entries Are  :")
    print("\n".join(f"Test Case: {test_case_name}, Reason: {error}" for test_case_name, error in skipped_entries))

