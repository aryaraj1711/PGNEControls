'''socks client to connect to socks server on kioSimulator to send Events from kalki.io'''

import socks
import time 

'''send_event_to_device_from_simulator() to send events from kalki.io(simulator) to kioe device'''

def send_event_to_device_from_simulator(ipaddr):
	time.sleep(5)
	print("IP address of Simulator :" + str(ipaddr))

	#Create connection
	s = socks.socksocket()
	s.set_proxy(socks.SOCKS5,ipaddr,8000)    #socks server port on kalki.io simulator
	s.connect(('127.0.0.1', 11004))

	#GPC subprotocol ACK frame to verify the received ACK
	i_hdr     = b'\x99'
	vers      = b'\x01'
	d_type    = b'\x99'
	t_id      = b'\x00\x00\x00\x01'
	d_len     = b'\x00\x00'

	ack_frame = i_hdr + vers + d_type + t_id + d_len   #ACK frame  \x99\x01\x99\x00\x00\x00\x01\x00\x00

	#GPC subprotocol headers (hex) for events from kalki.io
	info_hdr  = b'\x97'        			#0x97  is the header for Events from kalki.io 
	version   = b'\x01'		   			#version
	data_type = b'\x97'		   			#data_type same as header
	trans_id  = b'\x00\x00\x00\x01'		#transcation id
	header    = info_hdr + version + data_type + trans_id

	#Event data to be send
	msg = '{"GENPOINTDATA":[{"PointId":17,"value":0,"flags":128,"timeEpoch":1636374426025,"typeID":2,"resourceType":4}]}'
	data = str(msg.encode('utf-8').hex())
	lend = len(msg)
	hex_len = str('{:04x}'.format(lend))

	payload   = hex_len + data
	pdu = bytes.fromhex(payload)

	frame = header + pdu	            #Entire event frame including headers

	#Send Event to device
	print("Event Send : " + str(frame))
	s.sendall(frame)

	#set timeout for receive
	s.settimeout(5)
	data_rcv = s.recv(1024)
	print("Response : " + str(data_rcv))
	if(data_rcv != ack_frame):
		s.close()
		return 0
	time.sleep(2)
	s.close()
	return data_rcv[0]

'''send_command_to_device_from_simulator to send commands from kalki.io(simulator) to kioe device'''

def send_command_to_device_from_simulator(ipaddr):
	time.sleep(5)
	print("IP address of Simulator :" + str(ipaddr))

	#Create Connection
	s = socks.socksocket()
	s.set_proxy(socks.SOCKS5,ipaddr,8000)   #socks server port on kalki.io simulator
	s.connect(('127.0.0.1', 11004))   

	#GPC Command Response frame to verify the received frame
	i_hdr     = b'\x9E'
	vers      = b'\x01'
	d_type    = b'\x9E'
	t_id      = b'\x00\x00\x00\x01'
	d_len     = b'\x00\x29'

	cmd_rsp_frame = i_hdr + vers + d_type + t_id + d_len      #Command expected reponse header frame
	#\x9E\x01\x9E\x00\x00\x00\x01\x00\x29 + data

	#GPC subprotocol headers (hex) for commands from kalki.io
	info_hdr  = b'\x9D'    
	version   = b'\x01'
	data_type = b'\x9D'
	trans_id  = b'\x00\x00\x00\x01'
	header    = info_hdr + version + data_type + trans_id

	#Command frame    
	msg = '{"pointId":18,"commandType":2,"value":"16"}'
	data = str(msg.encode('utf-8').hex())
	lend = len(msg)
	hex_len = str('{:04x}'.format(lend))

	payload   = hex_len + data
	pdu = bytes.fromhex(payload)

	frame = header + pdu	        #complete frame

	#send command
	s.sendall(frame)
	print("Command Send : " + str(frame))

	#wait for response timeout
	s.settimeout(5)
	data_rcv = s.recv(1024)
	print("Command Response : " + str(data_rcv))
	if(data_rcv[0:9] != cmd_rsp_frame):
		s.close()
		return 0,0
	time.sleep(2)
	s.close()
	return data_rcv[9:].decode('utf-8'), data_rcv[0]

def send_custom_command_to_device_from_simulator(ipaddr,point_id,cmd_type,value):
	time.sleep(5)
	print("IP address of Simulator :" + str(ipaddr))

	#Create Connection
	s = socks.socksocket()
	s.set_proxy(socks.SOCKS5,ipaddr,8000)   #socks server port on kalki.io simulator
	s.connect(('127.0.0.1', 11004))   

	#GPC Command Response frame to verify the received frame
	i_hdr     = b'\x9E'
	vers      = b'\x01'
	d_type    = b'\x9E'
	t_id      = b'\x00\x00\x00\x01'
	d_len     = b'\x00\x29'

	cmd_rsp_frame = i_hdr + vers + d_type + t_id + d_len      #Command expected reponse header frame
	#\x9E\x01\x9E\x00\x00\x00\x01\x00\x29 + data

	#GPC subprotocol headers (hex) for commands from kalki.io
	info_hdr  = b'\x9D'    
	version   = b'\x01'
	data_type = b'\x9D'
	trans_id  = b'\x00\x00\x00\x01'
	header    = info_hdr + version + data_type + trans_id

	#Command frame    
	msg = '{"pointId":'+str(point_id)+',"commandType":'+str(cmd_type)+',"value":'+str(value)+'}'
	data = str(msg.encode('utf-8').hex())
	lend = len(msg)
	hex_len = str('{:04x}'.format(lend))

	payload   = hex_len + data
	pdu = bytes.fromhex(payload)

	frame = header + pdu	        #complete frame

	#send command
	s.sendall(frame)
	print("Command Send : " + str(frame))

	#wait for response timeout
	s.settimeout(5)
	data_rcv = s.recv(1024)
	if not data_rcv:
		print("command timeout")
		return 0,0
	print("Command Response : " + str(data_rcv))
	if(data_rcv[0:9] != cmd_rsp_frame):
		s.close()
		return 0,0
	time.sleep(2)
	s.close()
	return data_rcv[9:].decode('utf-8'), data_rcv[0]	


def send_select_to_device_from_simulator(ipaddr):
	time.sleep(5)
	print("IP address of Simulator :" + str(ipaddr))

	#Create Connection
	s = socks.socksocket()
	s.set_proxy(socks.SOCKS5,ipaddr,8000)   #socks server port on kalki.io simulator
	s.connect(('127.0.0.1', 11004))   

	#GPC Command Response frame to verify the received frame
	i_hdr     = b'\x9E'
	vers      = b'\x01'
	d_type    = b'\x9E'
	t_id      = b'\x00\x00\x00\x01'
	d_len     = b'\x00\x29'

	cmd_rsp_frame = i_hdr + vers + d_type + t_id + d_len      #Command expected reponse header frame
	#\x9E\x01\x9E\x00\x00\x00\x01\x00\x29 + data

	#GPC subprotocol headers (hex) for commands from kalki.io
	info_hdr  = b'\x9D'    
	version   = b'\x01'
	data_type = b'\x9D'
	trans_id  = b'\x00\x00\x00\x01'
	header    = info_hdr + version + data_type + trans_id

	#Command frame    
	msg = '{"pointId":18,"commandType":1,"value":"89"}'
	data = str(msg.encode('utf-8').hex())
	lend = len(msg)
	hex_len = str('{:04x}'.format(lend))

	payload   = hex_len + data
	pdu = bytes.fromhex(payload)

	frame = header + pdu	        #complete frame

	#send command
	s.sendall(frame)
	print("Command Send : " + str(frame))

	#wait for response timeout
	s.settimeout(5)
	data_rcv = s.recv(1024)
	print("Command Response : " + str(data_rcv))

	# if(data_rcv[0:9] != cmd_rsp_frame):
	# 	s.close()
	# 	return 0,0
	
	time.sleep(5)

	#Command frame    
	msg = '{"pointId":18,"commandType":2,"value":"89"}'
	data = str(msg.encode('utf-8').hex())
	lend = len(msg)
	hex_len = str('{:04x}'.format(lend))

	payload   = hex_len + data
	pdu = bytes.fromhex(payload)

	frame = header + pdu	        #complete frame

	#send command
	s.sendall(frame)
	print("Command Send : " + str(frame))

	#wait for response timeout
	s.settimeout(5)
	data_rcv = s.recv(1024)
	print("Command Response : " + str(data_rcv))
	if(data_rcv[0:9] != cmd_rsp_frame):
		s.close()
		return 0,0
	
	s.close()
	return data_rcv[9:].decode('utf-8'), data_rcv[0]
