import socket, ssl
import time
import struct
import os
import sys
import platform

def CompareDicts(dict1, dict2):
    if isinstance(dict1,dict) and isinstance(dict2,dict):
        if dict1 == dict2:
            return 1
    return 0

# commented here, defined in DccpConnectivity.py
#def PingTest(IPAddr, WaitTime=30):
#
#       param = '-n' if platform.system().lower()=='windows' else '-c'
#       response = os.system("ping "+param+" 1 " + IPAddr)
#
#       if response == 0:
#               print (IPAddr + ' : Reboot successful!')
#               return True
#       else:
#               print (IPAddr + ' : Rebooting.')
#
#       sleep_wait = 1
#       max_ping_wait = WaitTime/sleep_wait
#       count = 0
#       while count < max_ping_wait and os.system("ping "+param+" 1 " + IPAddr):
#               sys.stderr.write('.')
#               time.sleep(sleep_wait)
#               count += 1
#
#       if count < max_ping_wait:
#               print (IPAddr + ' : Reboot successful!')
#               return True
#       else:
#               print (IPAddr + ' : Reboot un-successful!')
#               return False
#       return False
