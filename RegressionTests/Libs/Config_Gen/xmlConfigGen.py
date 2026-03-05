import xml.etree.ElementTree as ET
import copy
from globals  import *
import sys
import os ,inspect
import re
import string
import random
totalpoints = 200
startRow    = 20
ethname     ="enp0s3"
def CDATA(text=None):
    element = ET.Element('![CDATA[')
    element.text = text
    return element
ET._original_serialize_xml = ET._serialize_xml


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


def createRows(Node):
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    srowtree = ET.parse(path+'/SROW.xml')
    srow = srowtree.getroot()
    srow.attrib['Number'] = str(startRow-1)
    srow[0].text = str(startRow-1)
    print((srow[0].text))
    Node.append(srow)
    count = 2
    for x in range(startRow,startRow+totalpoints):
        rowcopy = copy.deepcopy(srow)
        rowcopy.attrib["Number"] = str(x)
        rowcopy[0].text = str(x)
        rowcopy[3].text = ""
        rowcopy[3].append(CDATA(pointselheader+""""100001BD"""+str(count)+'"'+pointselFooter))
        count = count+1
        Node.append(rowcopy)
        progress(10+(count)*(30)/(startRow+totalpoints),100,"Creating Profile Rows")
    #srowtree.write('output.xml')

def createMRow(Node):
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    mrowtree = ET.parse(path+'/MrowHSB.xml')
    mrow = mrowtree.getroot()
    Node.append(mrow)
    count = 2
    for child in mrow:
        count = int(child[0].attrib["Number"])
        break

    for x in range(startRow,startRow+totalpoints):
        rowcopy = copy.deepcopy(mrow)
        rowcopy.tag = "MRow"+str(x)
        rowcopy.attrib["Number"] = str(x)
        for child in rowcopy:
            child[0].attrib["Number"]=str(count)
            child[0][1].text = str(count);
        count = count+1
        Node.append(rowcopy)
        progress(40+(count)*(30)/(startRow+totalpoints),100,"Creating Mappings")
        #print(ET.tostring(rowcopy, encoding="us-ascii", method="xml"))

def progress(count, total, status=''):
    bar_len = 60
    filled_len = int(round(bar_len * count / float(total)))

    percents = round(100.0 * count / float(total), 1)
    bar = '=' * filled_len + '-' * (bar_len - filled_len)

    sys.stdout.write('[%s] %s%s ...%s\r' % (bar, percents, '%', status))
    sys.stdout.flush()

def createMRowmqtt(Node):
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    mrowtree = ET.parse(path+'/Mrowmqtt.xml')
    mrow = mrowtree.getroot()
    Node.append(mrow)
    count = 2
    for x in range(startRow,startRow+totalpoints):
        rowcopy = copy.deepcopy(mrow)
        rowcopy.tag = "MRow"+str(x)
        rowcopy.attrib["Number"] = str(x)
        for child in rowcopy:
            child[0].attrib["Number"]=str(count)
            child[0][0].text = str(x);
            child[0][2].text = "100001BD"+str(count);
        count = count+1
        Node.append(rowcopy)
        progress(40+(count)*(30)/(startRow+totalpoints),100,"Creating Mappings")
        #print(ET.tostring(rowcopy, encoding="us-ascii", method="xml"))
def createMRowmqttcustom(Node):
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    mrowtree = ET.parse(path+'/Mrowmqtt_custom.xml')
    mrow = mrowtree.getroot()
    Node.append(mrow)
    count = 2
    for x in range(startRow,startRow+totalpoints):
        rowcopy = copy.deepcopy(mrow)
        rowcopy.tag = "MRow"+str(x)
        rowcopy.attrib["Number"] = str(x)
        for child in rowcopy:
            child[0].attrib["Number"]=str(count)
            child[0][0].text = str(x);
            child[0][9][0][2].text = "100001BD"+str(count);

        count = count+1
        Node.append(rowcopy)
        progress(40+(count)*(30)/(startRow+totalpoints),100,"Creating Mappings")


def createxmlForTags(nop,slave,username="",password="",isTls=False,mainip="",standbyip="",ifacename="enp0s3",brokeraddr=None):
    global totalpoints
    global startRow
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    print((nop,slave,path))
    totalpoints = nop
    val = 2
    if slave == "MQTT":
        tree = ET.parse(path+'/mqttinput.xml')
    elif slave == "MQTTCUSTOM":
        tree = ET.parse(path+'/mqttinput_custom.xml')
    else:
        startRow    = 20
        tree = ET.parse(path+'/dnphsb.xml')
    root = tree.getroot()

    for Node in root.iter('MQSAMPMSG'):
        Node.append(CDATA(Node.text))
        Node.text = ""
        break
    if mainip !="":
        for Node in root.iter('MAINIP'):
            Node.text = mainip
            break
    if standbyip !="":
        for Node in root.iter('STANDBYIP'):
            Node.text = standbyip
            break
    if ifacename != "enp0s3":
        for Node in root.iter('ETHINTERFACE'):
            Node[0][1].text=ifacename
            break
    for Chan in root.iter('Channel'):
        for child in Chan:
            for Node in child:
                if Node.tag == "URL":
                    if brokeraddr:
                        Node.text = brokeraddr
                if Node.tag == "CLIENTID":
                    res = ''.join(random.choice(string.ascii_uppercase + string.digits) for x in range(random.randint(8, 10)))
                    Node.text = res
                if Node.tag == "MQTTUSRNAME":
                    if slave == "MQTT":
                        Node.text = username
                if Node.tag == "MQTTPASSWD":
                    if slave == "MQTT":
                        Node.text = password
                if isTls == True:
                    if Node.tag == "MQTTDEVCERT":
                        if slave == "MQTT":
                            Node.text = "Channel1_DC.pem"
                    if Node.tag == "MQTTDEVKEY":
                        if slave == "MQTT":
                            Node.text = "Channel1_key.pem"
                    if Node.tag == "MQTTROOTCA":
                        if slave == "MQTT":
                            Node.text = "Channel1_sat-root.pem"
            break

    for Node in root.iter('Node'):
        if Node.attrib["Number"] == "1":
            #print(Node.attrib["DisplayName"])
            break
    #creating Rows
    progress(10,100,"Creating Profile Rows")
    #print("Creating profile rows")
    createRows(Node[1])
    progress(40,100,"Creating Mapping")

    for Node in root.iter('ID1'):
        for child in Node:
            if child.tag == "M1":
                if slave == "MQTT":
                    createMRowmqtt(child)
                elif slave== "MQTTCUSTOM":
                    createMRowmqttcustom(child)
                else:
                    createMRow(child)
                break
        break
    for Node in root.iter('GENERAL'):
        Node[11].text = str(totalpoints+startRow)
        Node[12].text = str(totalpoints+startRow)
        break;
    progress(80,100,"Creating configuration")
    #print("Generating output xml - config.xml")
    tree.write(path+"/ConfigBundle/Config.xml")

    for Node in root.iter('HSBT'):
        Node.text = "StandBy"
    if slave == "MQTT":
        progress(90,100,"Creating HSB configuration")
        #print("Generating output xml - config.xml")
        tree.write(path+"/HSBConfig.xml")

    progress(100,100,"Done                           ")
    #print("Done")

    #print(rowcopy.attrib)
    #for c in file.findall(".//c"):
    #dupe = copy.deepcopy(c) #copy <c> node
    #b.append(dupe) #insert the new node

def register_all_namespaces(filename):
    namespaces = dict([node for _, node in ET.iterparse(filename, events=['start-ns'])])
    for ns in namespaces:
        ET.register_namespace(ns, namespaces[ns])

def putTagValue(tag,value,attr=None,attrValue=None,parent=None,parentAttr=None,parentAttrValue=None):
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    print(path)
    register_all_namespaces(path+"/ConfigurationModification/Config.xml")
    tree  = ET.parse(path+"/ConfigurationModification/Config.xml")
    root  = tree.getroot()
    found = False
    baseNode =root;
    if parent!=None :
        for requiredParent in root.iter(parent):
            if parentAttr:
                if requiredParent.attrib[parentAttr] == parentAttrValue:
                    baseNode = requiredParent
                    break
            else:
                baseNode = requiredParent
                break
    for requiredTag in baseNode.iter(tag):
        if attr:
            if requiredTag.attrib[attr] == attrValue:
                found = True
                requiredTag.text = value
                break
        else:
            found = True
            requiredTag.text = value
            break

    for Node in root.iter('MQSAMPMSG'):
        Node.append(CDATA(Node.text))
        Node.text = ""
        break

    tree.write(path+"/ConfigurationModification/Config.xml")
    return(found,path+"/ConfigurationModification/Config.xml")

def putTagValueForAllParents(tag, value, attr=None, attrValue=None, parent=None, parentAttr=None, parentAttrValue=None):
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    print(path)
    register_all_namespaces(path + "/ConfigurationModification/Config.xml")
    tree = ET.parse(path + "/ConfigurationModification/Config.xml")
    root = tree.getroot()
    found = False
    baseNodes = [root]  # Default to root if no parent is specified
    if parent is not None:
        baseNodes = []
        for requiredParent in root.iter(parent):
            if parentAttr:  # Check parent attribute
                if requiredParent.attrib.get(parentAttr) == parentAttrValue:
                    baseNodes.append(requiredParent)
            else:  # No attribute condition, add all matching parents
                baseNodes.append(requiredParent)

    # Update the required tags under all matching parents
    for baseNode in baseNodes:
        for requiredTag in baseNode.iter(tag):
            if attr:  # Check attribute of the tag
                if requiredTag.attrib.get(attr) == attrValue:
                    found = True
                    requiredTag.text = value
            else:  # No attribute condition, update all matching tags
                found = True
                requiredTag.text = value

    for Node in root.iter('MQSAMPMSG'):
        Node.append(CDATA(Node.text))
        Node.text = ""
        break

    tree.write(path + "/ConfigurationModification/Config.xml")

    return found, path + "/ConfigurationModification/Config.xml"

def putTagValueWithoutAttr(tag,value,attr=None,attrValue=None,childparent=None,parent=None,parentAttr=None,parentAttrValue=None):
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    print(path)
    register_all_namespaces(path+"/ConfigurationModification/Config.xml")
    tree  = ET.parse(path+"/ConfigurationModification/Config.xml")
    root  = tree.getroot()
    found = False
    baseNode =root;
    if parent!=None :
        for requiredParent in root.iter(parent):
            if parentAttr:
                if requiredParent.attrib[parentAttr] == parentAttrValue:
                    baseNode = requiredParent
                    break
            else:
                baseNode = requiredParent
                break
    for i in baseNode.iter(childparent):
        baseNode=i
        break



    for requiredTag in baseNode.iter(tag):
        if attr:
            if requiredTag.attrib[attr] == attrValue:
                found = True
                requiredTag.text = value
                break
        else:
            found = True
            requiredTag.text = value
            break

    for Node in root.iter('MQSAMPMSG'):
        Node.append(CDATA(Node.text))
        Node.text = ""
        break

    tree.write(path+"/ConfigurationModification/Config.xml")
    return(found,path+"/ConfigurationModification/Config.xml")


def getTagValue(tag,value=None,attr=None,attrValue=None,parent=None,parentAttr=None,parentAttrValue=None):
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    print(path)
    tree  = ET.parse(path+"/ConfigurationModification/Config.xml")
    root  = tree.getroot()
    isfound = False
    baseNode =root;
    if parent!=None :
        for requiredParent in root.iter(parent):
            if parentAttr:
                if requiredParent.attrib[parentAttr] == parentAttrValue:
                    baseNode = requiredParent
                    break
            else:
                baseNode = requiredParent
                break
    for requiredTag in baseNode.iter(tag):
        if attr:
            if requiredTag.attrib[attr] == attrValue:
                isfound = True
                return(requiredTag.text)
                
        else:
            isfound = True
            return(requiredTag.text)
            

def addTagToConfig(newtag,parent,parentAttribs={},subparent=None,subparentAttribs={},newvalue=None,newTagattrib={}):
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    tree  = ET.parse(path+"/ConfigurationModification/Config.xml")
    root  = tree.getroot()
    found = False
    baseNode =root;
    if parent!=None :
        for requiredParent in root.iter(parent):
            if parentAttribs:
                if requiredParent.attrib:
                    if all(item in list(requiredParent.attrib.items()) for item in list(parentAttribs.items())):
                        if subparent:
                            for requiredsubParent in requiredParent.iter(subparent):
                                if subparentAttribs:
                                    if requiredsubParent.attrib:
                                        if all(item in list(requiredsubParent.attrib.items()) for item in list(subparentAttribs.items())):
                                            baseNode = requiredsubParent
                                            found = True
                                            break
                                else:
                                    baseNode = requiredsubParent
                                    found = True
                                    break
                            if found:
                                break;
                        else:
                            baseNode = requiredParent
                            found = True
                            break
            else:
                if subparent:
                    for requiredsubParent in requiredParent.iter(subparent):
                        if subparentAttribs:
                            if requiredsubParent.attrib:
                                if all(item in list(requiredsubParent.attrib.items()) for item in list(subparentAttribs.items())):
                                    baseNode = requiredsubParent
                                    found = True
                                    break
                        else:
                            baseNode = requiredsubParent
                            found = True
                            break
                else:
                    baseNode = requiredParent
                    found = True
                    break
    # for requiredTag in baseNode.iter(tag):
    if found:
        alreadyExists=False
        for item in baseNode.iter(newtag):
            print("already exists")
            alreadyExists=True
            if newvalue:
                item.text = newvalue
            for key,val in  newTagattrib:
                item.set(key,val)
            break;
        if not alreadyExists:
            print("does not exists")
            item = ET.SubElement(baseNode,newtag,newTagattrib)
            if newvalue:
                item.text = newvalue

    for Node in root.iter('MQSAMPMSG'):
        Node.append(CDATA(Node.text))
        Node.text = ""
        break

    tree.write(path+"/ConfigurationModification/Config.xml")
    return(found,path+"/ConfigurationModification/Config.xml")

def getsfOffsetDict(block,sfblocktype):
    sfOffsetDict={}
    for point in block.iter('point'):
        if point.attrib["type"]=="sunssf":
            sfOffsetDict[point.attrib["id"]] = [point.attrib["offset"],sfblocktype]
    return  sfOffsetDict

def addAllModelpoints(profile,M1,GENERAL,modelids):
	path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
	sunspec_datatypes=["uint16", "int16", "sunssf", "acc32", "enum16", "uint32", "bitfield16", "bitfield32", "pad", "int32", "enum32", "eui48", "float32", "acc64", "count", "acc16", "int64"]
	currrow=18
	point_info=[]
	for modelid in modelids:
		# print modelid
		filename="smdx_{0:05d}.xml".format(int(modelid))
		# print(filename)
		if(os.path.exists(path+'/../../gpc/TestFiles/common/Sunspec/models/'+filename)):
			modelTree = ET.parse(path+'/../../gpc/TestFiles/common/Sunspec/models/'+filename)
			modelRoot = modelTree.getroot()
			currRepeatingBlock=0
			fixedlen=0
			sfOffsetDict={}
			for block in modelRoot.iter('block'):
				if "type" in block.attrib:
					if block.attrib["type"] == "fixed":
						fixedlen=int(block.attrib["len"])
						sfOffsetDict.update(getsfOffsetDict(block,"fixed"))
					elif block.attrib["type"] == "repeating":
						sfOffsetDict.update(getsfOffsetDict(block,"repeating"))

				else:
					fixedlen=int(block.attrib["len"])
					sfOffsetDict.update(getsfOffsetDict(block,"fixed"))
			# print sfOffsetDict
			for block in modelRoot.iter('block'):
				no_repeat=1
				block_type="fixed"
				if "type" in block.attrib:
					if block.attrib["type"] == "repeating":
						block_type="repeating"
						currRepeatingBlock=currRepeatingBlock+1
						no_repeat=4
				for block_repeat_count in range(no_repeat):

					for point in block.iter('point'):
						if point.attrib["type"] in sunspec_datatypes:
							point_info.append([str(point.attrib["id"]),int(modelid),block_type,block_repeat_count])
							srowtree = ET.parse(path+'/SROW_sunspec.xml')
							mrowtree = ET.parse(path+'/MROW_sunspec.xml')
							srow = srowtree.getroot()
							mrow = mrowtree.getroot()
							#SROW
							srow.attrib['Number'] = str(currrow)
							srow.find('GPID').text = str(currrow)
							srow.find('MODNO').text = str(modelid)
							srow.find('POINTID').text = str(point.attrib["id"])
							srow.find('POINTTYPE').text = str(point.attrib["type"])
							srow.find('NAME').text = "CH1N1PR"+str(currrow)
							if "type" in block.attrib:
								if block.attrib["type"] == "fixed":
									srow.find('RPTBLKNO').text = str(-1)
									srow.find('POINTOFFSET').text = str(point.attrib["offset"])
								elif block.attrib["type"] == "repeating":
									srow.find('RPTBLKNO').text = str(block_repeat_count+1)
									srow.find('POINTOFFSET').text = str(int(point.attrib["offset"])+(block_repeat_count*int(block.attrib["len"]))+fixedlen)
							else:
								srow.find('RPTBLKNO').text = str(-1)
								srow.find('POINTOFFSET').text = str(point.attrib["offset"])
							if "len" in point.attrib:
								srow.find('POINTSIZE').text = str(point.attrib["len"])
							else:
								srow.find('POINTSIZE').text = str(1)
							if "sf" in point.attrib:
								if sfOffsetDict[point.attrib["sf"]][1] == "fixed":
									srow.find('SFOFFSET').text = str(sfOffsetDict[point.attrib["sf"]][0])
								elif sfOffsetDict[point.attrib["sf"]][1] == "repeating":
									srow.find('SFOFFSET').text = str(int(sfOffsetDict[point.attrib["sf"]][0])+(block_repeat_count*int(block.attrib["len"]))+fixedlen)
							else:
								srow.find('SFOFFSET').text = str(0)

							#MROW
							mrow.tag = "MRow"+str(currrow)
							mrow.attrib["Number"] = str(currrow)
							MAP2 = mrow.find("MAP2")
							maprow =  MAP2.find("Row")
							KEY1 = maprow.find("KEY1")
							KEY1.text = str(currrow)
							MQUSRPATCH = maprow.find("MQUSRPATCH")
							for patch in MQUSRPATCH:
								patch_path = patch.find("PATH")
								if patch_path.text=="/point":
									patch_value = patch.find("VALUE")
									patch_value.text = str(point.attrib["id"])
								elif patch_path.text == "/modelid":
									patch_value = patch.find("VALUE")
									patch_value.text = str(modelid)
								elif patch_path.text == "/block":
									patch_value = patch.find("VALUE")
									if "type" in block.attrib:
										patch_value.text = block.attrib["type"]
									else:
										patch_value.text = "fixed"
								elif patch_path.text == "/blocknumber":
									patch_value = patch.find("VALUE")
									if "type" in block.attrib:
										if block.attrib["type"]=="repeating":
											patch_value.text = str(block_repeat_count)



							currrow = currrow + 1
							profile.append(srow)
							M1.append(mrow)
							# ET.dump(M1)
							# ET.dump(profile)
		else:
			path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
			tree = ET.parse(path + '/../../gpc/TestFiles/common/Sunspec/models/'+"model_{0:05d}.xml".format(int(modelid)))
			root = tree.getroot()
			for srow in root.iter("Row"):
				if (srow.find("GPC").text != "2"):
					continue
				profile.append(srow)
				srow.attrib['Number'] = str(currrow)
				srow.find('GPID').text = str(currrow)
				srow.find('EVENT').text = "1"
				srow.find('NAME').text = "CH1N1PR"+str(currrow)
				pointid =  srow.find("POINTID").text 
				RPTBLKNO =  srow.find("RPTBLKNO").text 
				block_type = 'fixed'
				if RPTBLKNO != "-1":
					block_type = "repeating"
				point_info.append([pointid,int(modelid),block_type,int(RPTBLKNO)])
				mrowtree = ET.parse(path+'/MROW_sunspec.xml')
				mrow = mrowtree.getroot()
				mrow.tag = "MRow"+str(currrow)
				mrow.attrib["Number"] = str(currrow)
				MAP2 = mrow.find("MAP2")
				maprow =  MAP2.find("Row")
				KEY1 = maprow.find("KEY1")
				KEY1.text = str(currrow)
				MQUSRPATCH = maprow.find("MQUSRPATCH")
				for patch in MQUSRPATCH:
					patch_path = patch.find("PATH")
					if patch_path.text=="/point":
						patch_value = patch.find("VALUE")
						patch_value.text = pointid
					elif patch_path.text == "/modelid":
						patch_value = patch.find("VALUE")
						patch_value.text = str(modelid)
					elif patch_path.text == "/block":
						patch_value = patch.find("VALUE")
						if RPTBLKNO != "-1":
							patch_value.text = "repeating"
						else:
							patch_value.text = "fixed"
					elif patch_path.text == "/blocknumber":
						patch_value = patch.find("VALUE")
						patch_value.text = str(RPTBLKNO)
				currrow = currrow + 1
				M1.append(mrow)

	currrow = int(currrow)
	GENERAL.find("MAXROW").text = str(currrow-1)
	GENERAL.find("NPOINTS").text = str(currrow-1)
	no_of_actual_points = currrow-18
	GENERAL.find("ACTUALNPOINTS").text = str(no_of_actual_points)
	return no_of_actual_points,point_info

def Create_sunspec_config(modelids):
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    tree = ET.parse(path+'/sunspec_input.xml')
    root = tree.getroot()
    no_of_actual_points=0
    point_info=[]
    for Chan in root.iter('Channel'):
        for child in Chan:
            for Node in child:
                if Node.tag == "CLIENTID":
                    res = ''.join(random.choice(string.ascii_uppercase + string.digits) for x in range(random.randint(8, 10)))
                    Node.text = res
            break
    GENERAL = root.find("GENERAL")
    for Node in root.iter('Node'):
        if Node.attrib["Number"] == "1":
            profile=Node.find('Profile')
            for ID1 in root.iter('ID1'):
                M1 = ID1.find("M1")
                if M1.tag == "M1":
                    no_of_actual_points,point_info=addAllModelpoints(profile,M1,GENERAL,modelids)
                    break
            break
    ET.dump(root)
    tree.write(path+"/ConfigurationModification/Config.xml")
    return(path+"/ConfigurationModification/Config.xml",no_of_actual_points,point_info)





if __name__ == '__main__':
    #arguments = len(sys.argv) - 1
    #slave = "DNP"
    #if arguments >=1:
    #       #startRow = sys.argv[1]
    #       totalpoints = int(sys.argv[1])
    #if arguments >=2:
    #       if sys.argv[2] == "MQTT":
    #               slave = "MQTT"

	#createxmlForTags(totalpoints,slave,"user","kalki",True)
	#createxmlForTags(totalpoints,MQTT,mainip="192.168.100.54",standbyip="192.168.100.27",ifacename="enp0s3")
	#createxmlForTags(100,"MQTTCUSTOM",username="",password="",isTls=False,mainip="192.168.52.71",standbyip="192.168.52.72",ifacename="enp0s3",brokeraddr="192.168.100.37")
	print (putTagValue("IP","192.168.20.50","Type","IP"))
	# m=[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 101, 102, 103, 111, 112, 113, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 160, 201, 202, 203, 204, 211, 212, 213, 214, 220, 302, 306, 401, 402, 403, 404, 501, 502, 601, 801, 802, 803, 804, 805, 806, 807, 808, 809, 63002, 64001, 64020, 64101, 64110, 64111, 64112]
	# m=[101]
	# Create_sunspec_config(m)
	# x=addTagToConfig("CONCURRENTREQ","Channel",parentAttribs={"Name":"IEEE 2030.5 Slave"},subparent="PRM",subparentAttribs={},newvalue="1",newTagattrib={})
	# print(x)	
	m=[701]
	print(Create_sunspec_config(m))
	# x=addTagToConfig("CONCURRENTREQ","Channel",parentAttribs={"Name":"IEEE 2030.5 Slave"},subparent="PRM",subparentAttribs={},newvalue="1",newTagattrib={})
	# print(x)