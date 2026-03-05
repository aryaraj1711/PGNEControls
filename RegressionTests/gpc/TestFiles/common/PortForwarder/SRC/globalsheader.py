watchList = []
watchdata = []

watchenabled = 0
forwardenabled =1
from threading import Thread, Lock
disconnect_count = 0

lock = Lock()

def getwatchenabled():
	global watchenabled
	return watchenabled

def setwatchenabled(enabled):
	global watchenabled
	lock.acquire()
	watchenabled = enabled
	lock.release()


def getforwardenabled():
	global forwardenabled
	return forwardenabled

def setforwardenabled(enabled):
	global forwardenabled
	lock.acquire()
	forwardenabled = enabled
	lock.release()

def appendtowatchlist(msgData):
	global watchList
	lock.acquire()
	watchList.append(msgData)  
	lock.release()

def appendtowatchdata(msgData):
	global watchdata
	lock.acquire()
	watchdata.append(msgData)  
	lock.release()

def getwatchdata():
	global watchdata
	return watchdata
def getwatchlist():
	global watchList
	return watchList

def clearwatchdata():
	global watchdata
	lock.acquire()
	watchdata.clear()
	lock.release()

def clearwatchlist():
	global watchList
	lock.acquire()
	watchList.clear()
	lock.release()

def getdisconnectcount():
	global disconnect_count
	return disconnect_count

def setdisconnect():
	global disconnect_count
	disconnect_count = disconnect_count + 1
	return disconnect_count