 
robot --output Result/1_FS.xml --exclude not_ready --include package_docker  -v DEV_IP:192.168.100.17 -v USERNAME:user -v PASSWORD:kalki --exclude not_ready --include package_docker fs\TestCases\Utils\SVNCheckout.robot
robot --output Result/2_FS.xml --exclude not_ready --include package_docker  -v DEV_IP:192.168.100.17 -v USERNAME:user -v PASSWORD:kalki --exclude not_ready --include package_docker fs\TestCases\InstallerScript\Docker_Package\DockerPackageInstall_CONNM01KA1904000016.robot
#robot --output Result/3_FS.xml --exclude not_ready --include package_docker  -v DEV_IP:192.168.100.17 -v USERNAME:user -v PASSWORD:kalki --exclude not_ready --include package_docker fs\Testcases\InstallerScript\DockerInstFrmSVN.robot
#robot --output Result/4_FS.xml --exclude not_ready --include package_docker  -v DEV_IP:192.168.100.17 -v USERNAME:user -v PASSWORD:kalki  \TestCases\KalkiioLicExport.robot

#robot --output Result/5_FS.xml  --exclude not_ready --include package_docker  -v DEV_IP:192.168.100.17 -v USERNAME:user -v PASSWORD:kalki  dccp\TestCases\Application_Functions\Dccp_ApplicationSettings.robot
#robot --output Result/6_FS.xml  --exclude not_ready --include package_docker  -v DEV_IP:192.168.100.17 -v USERNAME:user -v PASSWORD:kalki  dccp\TestCases\Application_Functions\Dccp_LicenseInstallFunctions.robot
#robot --output Result/7_FS.xml  --exclude not_ready --include package_docker  -v DEV_IP:192.168.100.17 -v USERNAME:user -v PASSWORD:kalki  dccp\TestCases\Application_Functions\Dccp_GenericFunctions.robot
#robot --output Result/8_FS.xml  --exclude not_ready --include package_docker  -v DEV_IP:192.168.100.17 -v USERNAME:user -v PASSWORD:kalki  dccp\TestCases\Application_Functions\Dccp_UpdateFunctions.robot
#robot --output Result/9_FS.xml  -v DEV_IP:192.168.100.17 -v USERNAME:user -v PASSWORD:kalki  dccp\TestCases\Application_Functions\Dccp_sysRsysLog.robot
#robot --output Result/10_FS.xml  -v DEV_IP:192.168.100.17 -v USERNAME:user -v PASSWORD:kalki  dccp\TestCases\Application_Functions\RBAC_GenericFunctins.robot

robot --output Result/11_FS.xml  --exclude not_ready --include package_docker  -v DEV_IP:192.168.100.17 -v USERNAME:user -v PASSWORD:kalki  dccp\TestCases 

#robot --output Result/12_FS.xml  -v DEV_IP:192.168.100.17 -v USERNAME:user -v PASSWORD:kalki  gpc\TestCases\SNMP\SNMP_V1.robot
#robot --output Result/13_FS.xml  -v DEV_IP:192.168.100.17 -v USERNAME:user -v PASSWORD:kalki  gpc\TestCases\SNMP\SNMP_V3_AUTH.robot
robot --output Result/14_FS.xml  --exclude not_ready --include package_docker  -v DEV_IP:192.168.100.17 -v USERNAME:user -v PASSWORD:kalki  gpc\TestCases 

rebot --output Final_Output.xml Result/*.xml




