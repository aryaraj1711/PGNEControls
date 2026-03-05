import signal
import threading
import DccpConnectivity
from robotremoteserver import RobotRemoteServer

server = RobotRemoteServer(DccpConnectivity, host='192.168.100.179' , port=2054, serve=False)
signal.signal(signal.SIGINT, lambda signum, frame: server.stop())
server_thread = threading.Thread(target=server.serve)
server_thread.start()
while server_thread.is_alive():
    server_thread.join(0.1)
