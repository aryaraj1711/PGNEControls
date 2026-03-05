import requests
import time
from datetime import datetime
import os
from lxml import etree
# from requests_pkcs12 import get
# from requests_pkcs12 import post
import urllib3
urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)
import sys
import Global_Vars
import requests  #new addition by Jim

#status code
status_error = -1
status_idle = 1
status_running = 2


def errorout(txtout, testname, testtxt=''):
    f=open(Global_Vars.results_directory_name + "/!clienttestresults.txt", "a")
    f.write("ERROR, " + testname + ", " + testtxt + ", " + datetime.now().strftime('%Y-%m-%d_%H_%M_%S') + "\n")
    f.close

    print(txtout)
    # quit()
    return

def loadSuite(HOST, testname, suite):
    # print >> sys.stderr,"runclient \nHOST :"+str(HOST)+"\n testname :"+str(testname)+"\n suite :"+str(suite)+"\n "+"Global_Vars.results_directory_name :"+str(Global_Vars.results_directory_name)+"\n"
    response = requests.get(HOST + "/clienttester/status", verify=False)
    if response.status_code != 200:
        print((response.status_code))
        errorout(response.content, testname)
        return False
        #quit()
    print((response.content))
    txt = response.content
    if b"Test Idle" not in txt:
        errorout("Client Tester is not idle, quitting.", testname)
        return False
        #exit()

    #Turning off timestamping makes getting the log easy, as in this case, it would be MAINT-001-Client.log
    #The log list returned will need to be scanned if timestamping is used, but that confirms that the most recent run is correct.
    if b"Timestamping ON" in txt:
        response = requests.get(HOST + "/clienttester/toggletimestamp", verify=False)
        if response.status_code != 200:
            print((response.status_code))
            errorout(response.content, testname)
            return False
            #quit()
        print((response.content))

    #This is not required, but cleaner I expect.
    response = requests.get(HOST + "/clienttester/testsuiteclose", verify=False)
    #need some general checking to see that responses are okay.
    if response.status_code != 200:
        print((response.status_code))
        errorout(response.content, testname)
        return False
        #quit()
    print((response.content))

    pheaders = {"Content-Type": "application/xml"}

    response = requests.post(url = HOST + "/clienttester/testsuite", headers=pheaders, data = suite, verify=False)
    if response.status_code != 200:
        print((response.status_code))
        errorout(response.content, testname)
        return False
        #quit()
    print((response.content))
    return True

def runSuite(HOST,testname):

    response = requests.get(HOST + "/clienttester/run", verify=False)
    if response.status_code != 200:
        print((response.status_code))
        errorout(response.content, testname)
        return False
        #quit()
    print((response.content))
    return True

def checkStatus(HOST):
    response = requests.get(HOST + "/clienttester/status", verify=False)
    txt = response.content
    if response.status_code != 200:
        return(status_error,txt)
    if b"Test Idle" in txt:
        return(status_idle,txt)
    if b"Test Running" in txt:
        return(status_running,txt)




    '''
   idl = "\\"
   while True:
    response = requests.get(HOST + "/clienttester/status", verify=False)
    if response.status_code != 200:
     #a failure here could be the system crashing. The restart of a failed tester has a 10 second wait.
     #do you want to try again in 15 seconds and see if the system is now up, but idle?
     print (response.status_code)
     print (response.content)
     time.sleep(15)
     response = requests.get(HOST + "/clienttester/status", verify=False)
     if response.status_code != 200:
      errorout("\n\nClient Tester appears to have crashed and not restarted. Log will not be downloaded. Exiting\n\n", testname, testtxt)
      #quit()
    txt = response.content
    if b"Test Idle" not in txt:
     if "\\" in idl:
      idl = "/"
     elif "/" in idl:
      idl = "-"
     else:
      idl = "\\"
     print(idl)#, end='\r')
     sys.stdout.flush()
     time.sleep(5)
     continue
    else:
     print("")
     break

   print(txt)

   # check for crash
   if testname not in txt.decode('utf-8'):
    errorout("\n\nClient Tester appears to have crashed. Log will not be downloaded. Exiting\n\n", testname, testtxt)
    #quit()
  '''
    #get result
def getLogs(HOST,testname):
    ret,txt = checkStatus(HOST)
    stxt = txt.decode('utf-8')
    table = etree.HTML(stxt).find("body/table")
    rows = iter(table)
    headers = [col.text for col in next(rows)]
    for row in rows:
        values = [col.text for col in row]
        #print(dict(zip(headers, values)))
        if testname not in values[1]:
            continue
        print(values)
        print(("\n\nTest " + values[1] + " had a result of " + values[2] + "\n\n"))
        print(testname)
        #do you want to do something with PASS/FAIL/ABORT...
        #print(values[2])
        f=open(Global_Vars.results_directory_name + "/!clienttestresults.txt", "a")
        f.write(values[2] + ", " + values[1][:35] + ", " + datetime.now().strftime('%Y-%m-%d_%H_%M_%S') + "\n")
        f.close

    #srvlog witn ...Client.log for client tester and cltlog with ...Server.log for server tester.
    #/clienttester/svrlog/MAINT-001-Client.log
    response = requests.get(HOST + "/clienttester/svrlog/" + testname + ".log", verify=False)
    if response.status_code != 200:
        print((response.status_code))
        errorout(response.content, testname)
        #quit()
        return (False,'')

    logfilename=Global_Vars.results_directory_name + "/" + testname + "_" + datetime.now().strftime('%Y-%m-%d_%H_%M_%S') +'.log'
    print (logfilename)
    with open(logfilename, 'wb') as f:
        f.write(response.content)

    print("Finished with log saved.")
    return (True,logfilename)

def getResult(HOST,testname):
    ret,txt = checkStatus(HOST)
    stxt = txt.decode('utf-8')
    table = etree.HTML(stxt).find("body/table")
    rows = iter(table)
    headers = [col.text for col in next(rows)]
    for row in rows:
        values = [col.text for col in row]
        #print(dict(zip(headers, values)))
        if testname not in values[1]:
            continue
        print(values)
        print(("\n\nTest " + values[1] + " had a result of " + values[2] + "\n\n"))
        print(testname)
        return values[2]
