#!/usr/bin/env python
#
# Send/receive UDP multicast packets.
# Requires that your OS kernel supports IP multicast.
#
# Usage:
#   mcast -s (sender, IPv4)
#   mcast -s -6 (sender, IPv6)
#   mcast    (receivers, IPv4)
#   mcast  -6  (receivers, IPv6)

MYPORT = 5353
MYGROUP_4 = '239.255.255.1'
MYGROUP_6 = 'ff05:0:0:0:0:0:0:00fb'
MYTTL = 1 # Increase to reach other networks
ipaddr       = "192.168.43.30"
modeport     = "https=5000"
instanceName = "smartenergy2"
domainname   = "tornado.site"
httpport     = "8081 "
subtypes = """{"subtypes":[{
                 "name":"tm",
                 "path":"/tm",
                 "mode":\""""+modeport+"""\",
                 "ip":\""""+ipaddr+"""\",
                 "instance":"tmsep",
                 "domainname":\""""+domainname+"""\"
                 },
                {
                 "name":"mup",
                 "path":"/mup",
                 "mode":\""""+modeport+"""\",
                 "ip":\""""+ipaddr+"""\",
                 "instance":"mupsep",
                 "domainname":\""""+domainname+"""\"
                 },
                 {
                 "name":"edev",
                 "path":"/edev",
                 "mode":\""""+modeport+"""\",
                 "ip":\""""+ipaddr+"""\",
                 "instance":"edevsep",
                 "domainname":\""""+domainname+"""\"
                 },
                 {
                    "name":"_smartenergy",
                    "path":"/dcap",
                    "mode":\""""+modeport+"""\",
                    "ip":\""""+ipaddr+"""\",
                    "instance":"smartenergy2",
                    "domainname":\""""+domainname+"""\"
                 }   ]
            }"""
import json
import time
import struct
import socket
import sys
import binascii
import sys, getopt
from dnslib.dns import DNSRecord,EDNS0,DNSError,QTYPE,RCODE,RR,PTR,SRV,TXT

def main():
    global ipaddr
    try:
        opts, args = getopt.getopt(sys.argv[1:],"s6i:",["ifile=","ofile="])
    except getopt.GetoptError:
        print('test.py -i <inputfile> -o <outputfile>')
        sys.exit(2)
    for opt, arg in opts:
        if opt == '-i':
            ipaddr = arg

    print(ipaddr)

    group = MYGROUP_6 if "-6" in sys.argv[1:] else MYGROUP_4

    if "-s" in sys.argv[1:]:
        sender(group)
    else:
        receiver(group)

    print('Input file is "', inputfile)
    print('Output file is "', outputfile)


def sender(group):
    addrinfo = socket.getaddrinfo(group, None)[0]

    s = socket.socket(addrinfo[0], socket.SOCK_DGRAM)

    # Set Time-to-live (optional)
    ttl_bin = struct.pack('@i', MYTTL)
    if addrinfo[0] == socket.AF_INET: # IPv4
        s.setsockopt(socket.IPPROTO_IP, socket.IP_MULTICAST_TTL, ttl_bin)
    else:
        s.setsockopt(socket.IPPROTO_IPV6, socket.IPV6_MULTICAST_HOPS, ttl_bin)
    print("Sending");
    while True:
        data = repr(time.time())
        s.sendto(data + '\0', (addrinfo[4][0], MYPORT))
        time.sleep(1)


def receiver(group):
    # Look up multicast group address in name server and find out IP version
    addrinfo = socket.getaddrinfo(group, None)[0]

    # Create a socket
    s = socket.socket(addrinfo[0], socket.SOCK_DGRAM)

    # Allow multiple copies of this program on one machine
    # (not strictly needed)
    s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)

    # Bind it to the port
    s.bind(('', MYPORT))

    group_bin = socket.inet_pton(addrinfo[0], addrinfo[4][0])
    # Join group
    if addrinfo[0] == socket.AF_INET: # IPv4
        mreq = group_bin + struct.pack('=I', socket.INADDR_ANY)
        s.setsockopt(socket.IPPROTO_IP, socket.IP_ADD_MEMBERSHIP, mreq)
    else:
        mreq = group_bin + struct.pack('@I', 0)
        s.setsockopt(socket.IPPROTO_IPV6, socket.IPV6_JOIN_GROUP, mreq)

    # Loop, printing any data we receive
    while True:
        data, sender = s.recvfrom(1500)
        #packet = binascii.unhexlify(data)
        datalen = len(data)
        d = DNSRecord.parse(data)
        if(d.questions):
            q = d.get_q()
            subtypesarr = json.loads(subtypes)
            for subtype in subtypesarr["subtypes"]:
                if(q.qname.label[0].decode("utf-8") == subtype["name"]):
                    print(( subtype["name"] + " service is asked for"))
                    namestring = ""
                    for p in q.qname.label:
                        namestring = namestring+p.decode("utf-8")+"."
                    a = d.reply()
                    subdomain = str(subtype["instance"]+"."+namestring);
                    print(subdomain)
                    a.add_answer(RR(namestring,QTYPE.PTR,ttl=4500,rdata=PTR(subdomain)))
                    #a.add_ar(*RR.fromZone("x.abc.com 3600 A 1.2.3.4"))
                    pathvar =" "
                    if(subtype["path"] != None and str(subtype["path"])!=""):
                        pathvar = '"path='+str(subtype["path"])+'"'
                    a.add_answer(*RR.fromZone(subdomain+' 120  SRV     0 0 '+httpport+domainname))
                    a.add_answer(*RR.fromZone(subdomain+' 4500 TXT     '+pathvar+' "txtvers=1" "'+str(subtype["mode"])+'" "dcap=/dcap" "level=-S1"'))
                    a.add_answer(*RR.fromZone(str(subtype["domainname"])+'    4500 A  '+str(subtype["ip"])))
                    print(a)
                    data = a.pack()
                    if (data[datalen-2] == 0):
                        if addrinfo[0] == socket.AF_INET:
                            print("broadcasting response")
                            s.sendto(data,(MYGROUP_4,5353));
                        else:
                            print("broadcasting ipv6 response")
                            s.sendto(data,(MYGROUP_6,5353));

                    else:
                        s.sendto(data,sender);
                    break




if __name__ == '__main__':
    main()
