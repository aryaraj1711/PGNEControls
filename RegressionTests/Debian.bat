set deviceip=192.168.100.52
set username=user
set password=kalki
set svn_path=http://192.168.100.212/svn/SYNCConnectBuilder/mut/SYNCConnect_V4.4.0_Sprint4_MUT2
set svn_rev=265
set svn_usr=nithin_ns
set svn_pwd=kalki123
robot --output Output/aa.xml  -v SVN_PATH:%svn_path% -v SVN_REV:%svn_rev% -v SVN_usr:%svn_usr% -v SVN_pwd:%svn_pwd% fs\TestCases\Utils\SVNCheckout.robot
FOR %%A IN (ubuntu-18.04.1-desktop-amd64-,ubuntu-18.04.1-server-amd64,ubuntu-16.04-desktop-amd64,ubuntu-16.04.3-server-amd64,ubuntu-16.04.4-desktop-i386,ubuntu-16.04.5-server-i386,ubuntu-14.04.5-desktop-amd64,ubuntu-14.04.5-server-amd64,ubuntu-14.04.5-desktop-i386,ubuntu-14.04.5-server-i386) DO (
ECHO %%A
robot --output Output/%%Ab.xml  -v DEV_IP:%deviceip% -v USERNAME:%username% -v PASSWORD:%password% -v item:%%A fs\TestCases\Utils\Vm_configuration\Startvm.robot
robot --output Output/%%Ac.xml  -v DEV_IP:%deviceip% -v USERNAME:%username% -v PASSWORD:%password% fs\TestCases\InstallerScript\DEB_Packages\PackageUninstall.robot
echo.%%A|findstr "ubuntu-14" >nul 2>&1
if not errorlevel 1 (
       robot --output Output/%%Ad.xml  --include ubuntu_V14 -v DEV_IP:%deviceip% -v USERNAME:%username% -v PASSWORD:%password% -v item:%%A fs\TestCases\InstallerScript\DEB_Packages\Package.robot
) else (
       robot --output Output/%%Ad.xml  --include package_debian_vms -v DEV_IP:%deviceip% -v USERNAME:%username% -v PASSWORD:%password% -v item:%%A fs\TestCases\InstallerScript\DEB_Packages\Package.robot
)
robot --output Output/%%Ae.xml --include package_debian -v DEV_IP:%deviceip% -v USERNAME:%username% -v PASSWORD:%password%  dccp\TestCases\Application_Functions\Dccp_ApplicationSettings.robot
robot --output Output/%%Af.xml --include package_debian -v DEV_IP:%deviceip% -v USERNAME:%username% -v PASSWORD:%password%  dccp\TestCases\Application_Functions\Dccp_BugFixes.robot
robot --output Output/%%Ag.xml --include package_debian -v DEV_IP:%deviceip% -v USERNAME:%username% -v PASSWORD:%password%  dccp\TestCases\Application_Functions\Dccp_GenericFunctions.robot
robot --output Output/%%Ah.xml --include package_debian -v DEV_IP:%deviceip% -v USERNAME:%username% -v PASSWORD:%password%  dccp\TestCases\Application_Functions\Dccp_KalkiLicenseTool.robot
robot --output Output/%%Ai.xml --include package_debian -v DEV_IP:%deviceip% -v USERNAME:%username% -v PASSWORD:%password%  dccp\TestCases\Application_Functions\Dccp_LicenseInstallFunctions.robot
robot --output Output/%%Aj.xml --include package_debian -v DEV_IP:%deviceip% -v USERNAME:%username% -v PASSWORD:%password%  dccp\TestCases\Application_Functions\Dccp_sysRsysLog.robot
robot --output Output/%%Ak.xml --include package_debian -v DEV_IP:%deviceip% -v USERNAME:%username% -v PASSWORD:%password%  dccp\TestCases\Application_Functions\Dccp_UpdateFunctions.robot
robot --output Output/%%Al.xml --include package_debian -v DEV_IP:%deviceip% -v USERNAME:%username% -v PASSWORD:%password%  dccp\TestCases\Application_Functions\RBAC_GenericFunctins.robot
robot --output Output/%%Am.xml -v DEV_IP:%deviceip% -v USERNAME:%username% -v PASSWORD:%password% -v item:%%A fs\TestCases\Utils\Vm_configuration\Shutdownvm.robot
)
rebot --output Final_Output.xml Output/*.xml

REM ubuntu-18.04.1-desktop-amd64-,ubuntu-18.04.1-server-amd64,ubuntu-16.04-desktop-amd64,ubuntu-16.04.3-server-amd64,ubuntu-16.04.4-desktop-i386,ubuntu-16.04.5-server-i386,ubuntu-14.04.5-desktop-amd64,ubuntu-14.04.5-server-amd64,ubuntu-14.04.5-desktop-i386,ubuntu-14.04.5-server-i386