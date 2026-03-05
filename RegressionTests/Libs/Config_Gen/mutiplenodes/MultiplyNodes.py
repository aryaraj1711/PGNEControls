import xml.etree.ElementTree as ET
import copy
import sys, getopt
import os ,inspect
import re
import string
import random
from datetime import datetime
epoch = datetime.utcfromtimestamp(0)
totalpoints = 200
startRow    = 20
ethname     ="enp0s3"
def CDATA(text=None):
    element = ET.Element('![CDATA[')
    element.text = text
    return element
ET._original_serialize_xml = ET._serialize_xml
randcount =1
pen_id =4295
lfdicount =1
totalcount = 0
coversioncount = 0

def curr_unix_time():
    return int((datetime.now() - epoch).total_seconds()-19800)

def _serialize_xml(write, elem, qnames, namespaces,short_empty_elements):
    # if elem.tag == '![CDATA[':
    #       if elem.tail == None:
    #               elem.tail =""
    #       write("<%s%s]]>%s" % (elem.tag, elem.text, elem.tail))
    #       return
    # elif elem.tag == 'M1':
    #       write(""" <M1 Number="1" Name="Channel-1 MQTT Peer_Subscriber_Node_1">""")
    #       for e in elem:
    #               ET._original_serialize_xml(
  #       write, e,qnames, namespaces,short_empty_elements)
    #       write(" </M1>")
    #       return
    # elif elem.tag == 'M3':
    #       write(""" <M3 Number="3" Name="Channel-2 HSB Master_Node_3" >""")
    #       for e in elem:
    #               ET._original_serialize_xml(
  #       write, e,qnames, namespaces,short_empty_elements)
    #       write(" </M3>")
    #       return
    # elif elem.tag == 'M2':
    #       write(""" <M2 Number="2" Name="Channel-2 HSB Master_Node_2" >""")
    #       for e in elem:
    #               ET._original_serialize_xml(
  #       write, e,qnames, namespaces,short_empty_elements)
    #       write(" </M2>")
    #       return
    # elif elem.tag == 'Channel':
    #       if elem.attrib["Name"] == "HSB Master":
    #               write("""  <Channel Number="""+'"'+str(elem.attrib["Number"])+'"' +""" Name="HSB Master" DisplayName="Channel-"""+str(elem.attrib["Number"])+""" HSB Master"  Type="Master">""")
    #               for e in elem:
    #                       ET._original_serialize_xml(
  #                             write, e,qnames, namespaces,short_empty_elements)
    #               write(" </Channel>")
    #               return
    #       elif elem.attrib["Name"] == "DNP TCP Slave":
    #               write("""   <Channel Number="""+'"'+str(elem.attrib["Number"])+'"' +""" Name="DNP TCP Slave" DisplayName="Channel-"""+str(elem.attrib["Number"])+""" DNP TCP Slave" Type="Slave">""")
    #               for e in elem:
    #                       ET._original_serialize_xml(
  #                             write, e,qnames, namespaces,short_empty_elements)
    #               write(" </Channel>")
    #               return
    #       else:
    #               return ET._original_serialize_xml(
  #                     write, elem,qnames, namespaces,short_empty_elements)
    # return ET._original_serialize_xml(
  #       write, elem,qnames, namespaces,short_empty_elements)

    if elem.tag == '![CDATA[':
        if elem.tail == None:
            elem.tail =""
        write("<%s%s]]>%s" % (elem.tag, elem.text, elem.tail))
        return
    elif elem.tag == 'Channel':
        channelstr="""  <Channel Number="""+'"'+str(elem.attrib["Number"])+'"'
        if(elem.attrib["Name"]!=None):
            channelstr=channelstr+""" Name="""+'"'+str(elem.attrib["Name"])+'"'
        if(elem.attrib["DisplayName"]!=None):
            channelstr=channelstr+""" DisplayName=\""""+str(elem.attrib["DisplayName"])+'"'
        if(elem.attrib["Type"]!=None):
            channelstr=channelstr+""" Type=\""""+str(elem.attrib["Type"])+'"'
        channelstr = channelstr + ">"
        write(channelstr)
        for e in elem:
            _serialize_xml(
            write, e,qnames, namespaces,short_empty_elements)
        write(" </Channel>")
        return
    elif elem.tag == 'Node':
        #print >>sys.stderr, elem.attrib["DisplayName"]
        NodeStr="""  <Node Number="""+'"'+str(elem.attrib["Number"])+'"'
        if(elem.attrib["DisplayName"]!=None):
            NodeStr=NodeStr+""" DisplayName=\""""+str(elem.attrib["DisplayName"])+'" >'
        write(NodeStr)
        for e in elem:
            ET._original_serialize_xml(
            write, e,qnames, namespaces,short_empty_elements)
        write(" </Node>")
        return
    else:
        # elem.tag == 'M2':
        match = re.findall(r"^[MS]\d",elem.tag)
        #print >>sys.stderr, match
        if len(match)>0:
            mstring="<"+elem.tag+' Number="'+str(elem.attrib["Number"])+'" Name="'+str(elem.attrib["Name"])+'" >'
            write(mstring)
            for e in elem:
                ET._original_serialize_xml(
                write, e,qnames, namespaces,short_empty_elements)
            write(" </"+elem.tag+">")
            return
        #print >>sys.stderr, ("channelstr "+ channelstr)
    return ET._original_serialize_xml(
write, elem,qnames, namespaces,short_empty_elements)
ET._serialize_xml = ET._serialize['xml'] = _serialize_xml


def progress(count, total, status=''):
    bar_len = 60
    filled_len = int(round(bar_len * count / float(total)))

    percents = round(100.0 * count / float(total), 1)
    bar = '=' * filled_len + '-' * (bar_len - filled_len)

    sys.stdout.write('[%s] %s%s ...%s\r' % (bar, percents, '%', status))
    sys.stdout.flush()

def gen_connectionid (conid):
    global lfdicount
    if conid == "" or conid == None:
        conid = "123456"
    newconid = int(conid)+lfdicount
    return str(newconid)

def gen_mrid():
    global randcount
    r = curr_unix_time()
    #r=0
    mrid="80020000"
    mrid= mrid+ "{:08x}".format(r)
    mrid= mrid+ "{:08x}".format(randcount)
    randcount = randcount+1
    mrid= mrid+ "{:08x}".format(pen_id)
    return mrid

def gen_lfdi():
    global lfdicount
    newlfdi = 0x1000 + lfdicount    
    lfdi  = "{:04x}".format(newlfdi)
    baseLFDI = "2BC514634237C63FD5B32EBDD5B8C4C3"
    baseLFDI = lfdi+baseLFDI+lfdi
    lfdicount = lfdicount +1
    return baseLFDI

def DuplicateIEEENode(node,NodeNo):
    IEEENode = copy.deepcopy(node)
    IEEENode.attrib["DisplayName"]= "DER Node - "+str(NodeNo)
    IEEENode.attrib["Number"]= str(NodeNo)

    for NPRM in IEEENode:
        for Node in NPRM:
            if NPRM.tag == "NPRM":
                if Node.tag == "NODENO":
                    Node.text = str(NodeNo)
                if Node.tag == "NTYPE":
                    Node.text = "0"
                if Node.tag == "LFDI":
                    Node.text = gen_lfdi()
                    print((Node.text))
                if Node.tag == "MupMrid":
                    Node.text = gen_mrid()
                if Node.tag == "ConnectionPointID":
                    Node.text = gen_connectionid(Node.text) 
            if Node.tag == "Mup":
                for mup in Node:
                    if mup.tag == "MupMrid":
                        mup.text = gen_mrid()        
    return IEEENode

def DuplicateSunSpecNode(node,NodeNo):
    global totalcount
    global coversioncount
    SunSpecNode = copy.deepcopy(node)
    SunSpecNode.attrib["DisplayName"]= "EndDevice - "+str(NodeNo)
    SunSpecNode.attrib["Number"]= str(NodeNo)
    startRowNum = totalcount -17
    coversioncount = totalcount
    for child in SunSpecNode:
        if child.tag == "NPRM":
            for Node in child:
                if Node.tag == "NODENO":
                    Node.text = str(NodeNo)
                if Node.tag == "DIVID":
                    Node.text = "Node"+str(NodeNo)
        if child.tag == "Profile":
            for Row in child:
                if Row.tag == "Row":
                    Num = int(Row.attrib["Number"])+round(startRowNum)+1;
                    Row.attrib["Number"] = str(Num)
                    for prof in Row:
                        if prof.tag == "GPID":
                            prof.text = str(Num);
                        if prof.tag == "NAME":
                            prof.text = "CH2N"+str(NodeNo)+"PR"+str(Num);
                    totalcount = Num

    return SunSpecNode

def CoversionNodes(node,ieeeno,sunsno):
    startRowNum = coversioncount -17
    conversionNode = ET.Element("M"+str(sunsno))
    conversionNode.attrib["Number"]= str(sunsno)
    conversionNode.attrib["Name"]= "Channel-2 SunSpec Modbus Master_Node_"+str(sunsno)
    for mnode in node:
        node = mnode
    for child in mnode:
        rownum = int(child.attrib["Number"]     )
        rownum = rownum + (startRowNum)+1
        #print(rownum)
        childrow = ET.Element("MRow"+str(rownum))
        childrow.attrib["Number"] = str(rownum)
        for Node1 in child:
            noderow = ET.Element("MAP"+str(ieeeno))
            noderow.attrib["Number"] = str(ieeeno)
            noderow.attrib["SNODE"] = "Channel-1 IEEE 2030.5 Client_Node_"+str(ieeeno)
            for row in Node1:
                rowcopy = copy.deepcopy(row)
                rowid = None
                for elem in rowcopy:
                    if elem.tag == "Id":
                        if rowid != None:
                            elem.text = gen_mrid()
                    if elem.tag =="FunctionSet":
                        if elem.text == "1":
                            rowid = elem
                noderow.append(rowcopy)
                break
            childrow.append(noderow)
            break
        conversionNode.append(childrow)
    return conversionNode
def printNode(node):    
    specific_element_string = ET.tostring(node, encoding='utf-8').decode('utf-8')
    print(specific_element_string)

def CoversionMapping(baseNode,sunsno,count):    
    #startRowNum = coversioncount -17
    
    conversionNode = ET.Element("M"+str(sunsno))
    for mnode in baseNode:
        node = mnode   
    index =0   
    for child in node:
        rownum = int(child.attrib["Number"])
        #rownum = rownum +1
        #print(rownum)
        childrow = ET.Element("MRow"+str(rownum))
        childrow.attrib["Number"] = str(rownum)
        print(str(rownum))
        ieeeno = 3
        for i in range(count):    
            if ieeeno>=count:
                break  
            for Node1 in child:
                noderow = ET.Element("MAP"+str(ieeeno))
                print("MAP"+str(ieeeno))
                noderow.attrib["Number"] = str(ieeeno)
                noderow.attrib["SNODE"] = "Channel-1 IEEE 2030.5 Client_Node_"+str(ieeeno)
                for row in Node1:
                    rowcopy = copy.deepcopy(row)
                    rowid = None
                    for elem in rowcopy:
                        if elem.tag == "Id":
                            if rowid != None:
                                elem.text = gen_mrid()
                        if elem.tag =="FunctionSet":
                            if elem.text == "1":
                                rowid = elem
                    noderow.append(rowcopy)
                    break
                childrow.append(noderow)                
                break                
            ieeeno = ieeeno + 1
        childrownew = copy.deepcopy(childrow)
        node.remove(child)
        node.insert(index,childrownew)

        index = index +1
    #printNode(childrow)        
    return node
def find_parent(element, child):
    for node in element:
        if node == child:
            return element
        else:
            parent = find_parent(node, child)
            if parent is not None:
                return parent
    return None
def createxmlForNodes(basexml="/base.xml",sunspecip=None,ieee2030ip=None,count=4,mode="m-m",ifacename="enp0s3"):
    global totalpoints
    global totalcount
    global startRow
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    val = 2

    tree = ET.parse(path+basexml)
    root = tree.getroot()
    IEEEBaseChan = None
    SunspecBaseChan= None
    IEEENodeBaseNo = 1
    SunsNodeBaseNo = 2
    IEEENode =None
    SunsNode =None
    ConversionNode = None
    if ifacename != "enp0s3":
        for Node in root.iter('ETHINTERFACE'):
            Node[0][1].text=ifacename
            break
    for general in root.iter('GENERAL'):
        for nodes in general:
            if nodes.tag == "MAXROW":
                totalcount = int(nodes.text)
    for Chan in root.iter('Channel'):
        if(Chan.attrib["Name"]==None):
            continue
        if Chan.attrib["Name"] == "IEEE 2030.5 Slave":
            IEEEBaseChan = Chan
            for Node in Chan:
                if Node.tag == "Node":
                    IEEENode = Node
                    break

        elif Chan.attrib["Name"] == "SunSpec Modbus Master":
            SunspecBaseChan = Chan
            for Node in Chan:
                if Node.tag == "Node":
                    SunsNode = Node
                    break
    for Chan in root.iter('ID1'):
        ConversionNode = Chan
        break
    for Chan in root.iter('M2'):
        SunsBaseConv = Chan
        break
    if sunspecip!=None:
        for nod in SunsNode.iter('NPRM'):
            for elem in nod:
                if elem.tag =="IP":
                    elem.text  = sunspecip
    if ieee2030ip!=None:
        for nod in IEEEBaseChan.iter('PRM'):
            for elem in nod:
                if elem.tag =="Uri":
                    elem.text  = ieee2030ip

    ConversionNodeBase = copy.deepcopy(ConversionNode)


    x = 3

    while x < count:
        progress((x/count)*80,100,"\nCreating Duplicating IEEE Nodes")
        print(("\nFor Node "+str(x)+" : LFDI:"));
        ieeenode  = DuplicateIEEENode(IEEENode,x)
        IEEEBaseChan.append(ieeenode)
        progress(((x+0.5)/count)*80,100,"\nCreating Sunspec Nodes")
        if(mode=="m-m"):
            sunnode  = DuplicateSunSpecNode(SunsNode,x+1)
            SunspecBaseChan.append(sunnode)
            node  = CoversionNodes(ConversionNodeBase,x,x+1)
            ConversionNode.append(node)
            x = x+2
        else:
            x = x+1   

    if(mode!="m-m"):
        for child in ConversionNode:
            firstConv = child
            break
        node =CoversionMapping(ConversionNode,2,x)
        #specific_element_string = ET.tostring(node, encoding='utf-8').decode('utf-8')
        #print(specific_element_string)
        #parent = find_parent(root,SunsBaseConv)
        #printNode(firstConv)
        ConversionNode.remove(node)
        ConversionNode.insert(0,node)


    for general in root.iter('GENERAL'):
        for nodes in general:
            if nodes.tag == "MAXROW":
                nodes.text = str(totalcount)
            if nodes.tag == "NPOINTS":
                nodes.text = str(totalcount)

    print(("\nTotal Rows = "+str(totalcount)))

    progress(80,100,"\nCreating configuration")
    #tree = ET.ElementTree(node)
    tree.write(path+"/ieee.xml")

    progress(100,100,"Done ")


def getsfOffsetDict(block,sfblocktype):
    sfOffsetDict={}
    for point in block.iter('point'):
        if point.attrib["type"]=="sunssf":
            sfOffsetDict[point.attrib["id"]] = [point.attrib["offset"],sfblocktype]
    return  sfOffsetDict




if __name__ == '__main__':
    argv  =sys.argv[1:]
    try:
        opts, args = getopt.getopt(argv,"hi:s:u:c:m")
    except getopt.GetoptError:
        print ("MultiplyNodes.py -i <inputfile> -s <sunspec modbus ip> -u <ieee 2030.5 dcap url> -c <Total node count(slave&master)>")
        sys.exit(2)
    inputfile = "/base.xml"
    sunsip = "192.168.100.63"
    url = "https://10.2.0.1:5000/dcap"
    count = 4
    mode = "m-m"
    for opt, arg in opts:
        if opt == '-h':
            print("MultiplyNodes.py -i <inputfile> -s <sunspec modbus ip> -u <ieee 2030.5 dcap url> -c <Total node count(slave&master)> -m <1-m or m-m>")
            sys.exit()
        elif opt in ("-i"):
            inputfile = arg
        elif opt in ("-s"):
            sunsip = arg
        elif opt in ("-u"):
            url = arg
        elif opt in ("-c"):
            count = int(arg)
        elif opt in ("-m"):
            mode = (arg)

    createxmlForNodes("/base.xml",sunsip,url,count,mode=mode)
