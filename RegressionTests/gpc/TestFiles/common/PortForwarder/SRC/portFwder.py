
import socket
import threading
import select
import sys
import time
terminateAll = False
import restInterface
from globalsheader import *
from threading import Thread
import os

def fillwatchdatamodbusserial(clientData):
	watchlist = getwatchlist()
	modbus_TCP_COMMANDINDEX = 1
	modbus_TCP_REGISTERINDEX = 2
	dowatch =1
	data = None	
	command = clientData[int(modbus_TCP_COMMANDINDEX)]		
	register = clientData[int(modbus_TCP_REGISTERINDEX)]
	register = register << 8			
	register = register | clientData[int(modbus_TCP_REGISTERINDEX+1)]
	count = clientData[int(modbus_TCP_REGISTERINDEX)+2]
	count = count <<8
	count = count | clientData[int(modbus_TCP_REGISTERINDEX)+3]
	value = None
	if(int (command) == 16):		
		value = clientData[int(modbus_TCP_REGISTERINDEX)+5]
		value = value << 8			
		value = value | clientData[int(modbus_TCP_REGISTERINDEX)+6]
	timestamp= int(time.time_ns()/1000)

	for watch in watchlist:	
		dowatch =0
		if(int(command) == int(watch.command)):			
			if(int(register)== int(watch.register) or watch.register == None):
				dowatch = 1
				break
				
	if(dowatch ==1):
		data = watchDataObj(command,register,count,value,timestamp)
		appendtowatchdata(data)

def fillwatchdata(clientData):
	watchlist = getwatchlist()
	modbus_TCP_COMMANDINDEX = 7
	modbus_TCP_REGISTERINDEX = 8
	dowatch =1
	dopause = 0
	data = None	
	command = clientData[int(modbus_TCP_COMMANDINDEX)]		
	register = clientData[int(modbus_TCP_REGISTERINDEX)]
	register = register << 8			
	register = register | clientData[int(modbus_TCP_REGISTERINDEX+1)]
	count = clientData[int(modbus_TCP_REGISTERINDEX)+2]
	count = count <<8
	count = count | clientData[int(modbus_TCP_REGISTERINDEX)+3]
	value = None
	if(int (command) == 16):		
		value = clientData[int(modbus_TCP_REGISTERINDEX)+5]
		value = value << 8			
		value = value | clientData[int(modbus_TCP_REGISTERINDEX)+6]
	timestamp= int(time.time_ns()/1000)

	for watch in watchlist:	
		dowatch =0
		dopause =0
		if(int(command) == int(watch.command)):			
			if(int(register)== int(watch.register) or watch.register == None):
				dowatch = 1
				if(int(register)== int(watch.register) and int(watch.pause)):
					dopause = 1
				break
				
	if(dowatch ==1):
		data = watchDataObj(command,register,count,value,timestamp)
		appendtowatchdata(data)
	if(dopause ==1):
		forwardenable = getforwardenabled()
		if(forwardenable):
			setforwardenabled(0)
			watchlist.remove(watch)
		
class watchDataObj():
	def __init__(self,command,register,count,value,timestamp):
		self.command  = command
		self.register = register
		self.count = count
		self.value = value
		self.timestamp = timestamp

class ClientThread(threading.Thread):
	def __init__(self, clientSocket, targetHost, targetPort,protocol):
		threading.Thread.__init__(self)
		self.__clientSocket = clientSocket
		self.__targetHost = targetHost
		self.__targetPort = targetPort
		self.__protocol = protocol

	

	def run(self):
		print ("Client Thread started")
		self.__clientSocket.setblocking(0)
		
		targetHostSocket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
		targetHostSocket.connect((self.__targetHost, self.__targetPort))
		targetHostSocket.setblocking(0)
		
		clientData = []
		targetHostData = []
		terminate = False
		while not terminate and not terminateAll:
			inputs = [self.__clientSocket, targetHostSocket]
			outputs = []
			
			if len(clientData) > 0:
				outputs.append(self.__clientSocket)
				
			if len(targetHostData) > 0:
				outputs.append(targetHostSocket)
			
			try:
				inputsReady, outputsReady, errorsReady = select.select(inputs, outputs, [], 1.0)
			except Exception as e: 
				print (e)
				break

			forwardenable = getforwardenabled()
			for inp in inputsReady:
				if inp == self.__clientSocket:
					try:
						data = self.__clientSocket.recv(65535)
					except Exception as e: 
						print (e)
					
					if data != None:
						if len(data) > 0:
							if(forwardenable == 1):
								targetHostData = data
						else:
							terminate = True
				elif inp == targetHostSocket:
					try:
						data = targetHostSocket.recv(65535)
					except Exception as e: 
						print (e)
						
					if data != None:
						if len(data) > 0:
							if(forwardenable == 1):
								clientData = data
						else:
							terminate = True
						
			for out in outputsReady:
				if out == self.__clientSocket and len(clientData) > 0:
					if(forwardenable == 1):
						bytesWritten = self.__clientSocket.send(clientData)
						if bytesWritten > 0:						
							clientData = clientData[bytesWritten:]
				elif out == targetHostSocket and len(targetHostData) > 0:
					watcher = getwatchenabled()
					if(watcher==1):
						if(self.__protocol == "modbus_tcp"):
							fillwatchdata(targetHostData)
						elif(self.__protocol == "modbus_serial"):
							fillwatchdatamodbusserial(targetHostData)
					if(forwardenable == 1):
						bytesWritten = targetHostSocket.send(targetHostData)
						if bytesWritten > 0:
							targetHostData = targetHostData[bytesWritten:]
		
		setdisconnect()
		self.__clientSocket.close()
		targetHostSocket.close()
		print ("ClienThread terminating")

if __name__ == '__main__':
	if len(sys.argv) < 5:
		print ('Usage:\n\tpython portFwder <host> <port> <remote host> <remote port> <protocol>')
		print ('Example:\n\tpython portFwder localhost 5001 localhost 1502 modbus_tcp')
		sys.exit(0)		
	
	localHost = sys.argv[1]
	localPort = int(sys.argv[2])
	targetHost = sys.argv[3]
	targetPort = int(sys.argv[4])
	if(len(sys.argv)>5):
		protocol   = str(sys.argv[5])
	else :
		protocol = "modbus_tcp"

	os.system("npx kill-port "+ str(localPort))
	thread = Thread(target = restInterface.startRestServer, args = (8082, ))
	thread.start()
	
		
	serverSocket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
	serverSocket.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
	serverSocket.bind((localHost, localPort))
	serverSocket.listen(5)
	print ("Waiting for client...")
	#watchList.append()
	while True:
		try:
			clientSocket, address = serverSocket.accept()
		except KeyboardInterrupt:
			print ("\nTerminating...")
			terminateAll = True
			break
		ClientThread(clientSocket, targetHost, targetPort,protocol).start()
		
	serverSocket.close()