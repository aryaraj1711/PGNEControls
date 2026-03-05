# This folder contains the robot test cases for Regression testing of SyncConnect on various platforms and Sync2000. 

### To run the tests, from withing integration test docker (integration_test_server:V1), run "RunTests-Generic.sh" script.
    Usage of the script is as follows:

       ./RunTests-Generic.sh

       ENV variables to be set:
       ------------------------
       IP_ADDRESS: Ip address of target test system (prequisite: kioe should be installed and licensed)
       USERNAME: SSH user-name of target test system
       PASSWORD: SSH password of target test system
       SIMULATOR_IP_ADDRESS: Ip address of system used for running all simulators.
       INCLUDE_TAGS: Tests to be included
       SKIP_TAGS:  Tests to be skipped but shown in report (Eg. device specific tests like IP settings, which are not required in generic run)
   

===================
Deprecated steps (kept for reference):

# When Running the License Check Module, to test with hardware License tests, use the tag "hw_licCheck" or use the script file "RunTests_x86_LicenseCheck.sh"

  If device Licenses are not present already, After the tests are run, LicReq.hky will be created for the different required tests. Generate HW_LICENSE for all the Hkeys created in the folder
      dccp/Files/zLicenseCheck/LicenseVerification/Device<Number>/
  After creating Licenses corresponding to each Hky, place them in their respective folders, and rename them as "ProductLicense.tar.gz"

  Sample folder Device1 can be refered to get an idea.

---------------------------------------------------------------------------------------------------

### To run tests for specific platform, you may select and run individually, the following script files

    x86 - DEB              :      RunTests_x86_DEB.sh
        - DOCKER           :      RunTests_x86_DOCKER.sh
        - RPM              :      RunTests_x86_RPM.sh
        - adlinkmxe212     :      RunTests-x86-adlinkmxe212-DEB.sh
        - virtual          :      RunTests-x86-virtual.sh
        - sync2000         :      RunTests-sync2000-SELF_EXTRACTING.sh

### To run any of the scripts, following variables need to be given by the user.

  DEV_IP 		 	- Target Device IP
  USERNAME 		 	- Target Device SSH Access username
  PASSWORD 	 	 	- Target Device SSH Access password
  EXT_DEV_IP 	 		- Simulator device IP 
  EXT_DEV_USERNAME		- Simulator device username
  EXT_DEV_PASSWORD 		- Simulator device password
  OPENV_IP 			- If operating environment IP is different from Target device IP, else same as Target device IP
  PKG_TYPE 			- DEB, DOCKER or RPM
  LicFileLocation 		- Home location of the user in the Target device
  DEV_PORT 			- SSH port number of Target Device
  EXT_DEV_PORT 			- SSH port number of Simulator Device
  SYS_CMD_TYPE 			- System commands to be used , can be generic or hardware specific
  -v VALGRIND:True              - valgrind enabled (  -v SYS_CMD_TYPE:GENERIC)
  -v SANITIZER:True             - address sanitizer enabled in build
  

### Before Running the scripts, replace the Installation package as required for the Target system in the folder fs/InputFiles/<requiredPlatform>

### If using the robot docker environment to run the tests, following command can be taken as an example to start the tests, run the command withing the RegressionTests folder:

    docker run -it --rm --net=host -v $PWD:/home integration_test_server:V1 /bin/sh -c  /home/RunTests_x86_DEB.sh 



