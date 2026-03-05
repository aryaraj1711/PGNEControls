import lxml.etree
import struct, socket

BitMapping_modesSupported = {0:[20] , 1:[7] , 2:[6] , 3:[4,5] , 4:[23] , 5:[9] , 7:[17,18,19] , 8:[12,13,14] , 9:[26] , 10:[24] , 12:[15,16] , 13:[10,11]}

def incrementIP(base_ip,incr_value):
    ip2int = lambda ipstr: struct.unpack('!I', socket.inet_aton(ipstr))[0]

    ip_int = ip2int(base_ip)
    
    ip_int = ip_int + incr_value
    
    int2ip = lambda n: socket.inet_ntoa(struct.pack('!I', n))

    return int2ip(ip_int)

def checkifcontrolpresent(funcset,sourcexml):
    pathlist= sourcexml.split("GlobalResources/../")
    sourcexml= pathlist[0]+pathlist[1]
    lines = []
    with open(sourcexml, 'r') as f:
        lines = f.readlines()

    for line in lines:
        emp_str = ""
        if "DERControlBase_"+funcset in line and "DERControlBase_"+funcset+"_multiplier" not in line:
            for m in line:
                if m.isdigit():
                    emp_str = emp_str + m
            if emp_str != "":
                return 1
    return 0

def setBitAccordingToIndex(bitlist):
    listlen=len(bitlist)
    value=0
    if listlen != 0:
        for i in bitlist:
            shift = 1 << i
            value = value | shift
    return value

def applySpecialMappingModesSupportedAndModesEnabled(bitlist):
    listlen = len(bitlist)
    # maplen = len(BitMapping_modesSupported)
    mapkeys = BitMapping_modesSupported.keys()
    mapvalues = BitMapping_modesSupported.values()
    mappedvalue = 0
    i=0
    j=0
    if listlen != 0:
        for i in bitlist:
            for key,value in BitMapping_modesSupported.items():
                print(key)
                print(value)
                if i == key :
                    for j in value:
                        shift = 1 << j
                        mappedvalue = mappedvalue | shift
    return mappedvalue

