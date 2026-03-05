# import sunspec.core.client as client
import xml.etree.ElementTree as ET
from xml.dom import minidom
import os,inspect
from random import randint
from random import choice
import struct

sunspec_types={"uint16":1, "int16":1, "sunssf":1, "acc32":2, "enum16":1, "uint32":2, "bitfield16":1, "bitfield32":2, "pad":1, "int32":2, "enum32":2, "eui48":3, "float32":2, "acc64":4, "count":1, "acc16":1, "ipaddr":2, "int64":4, "ipv6addr":8, "uint64":4}
sunspec_signedtypes=["int16","sunssf","int32","int64"]
# def get_all_models(ip="0.0.0.0",port=502):
#       device = client.SunSpecClientDevice(client.TCP, 1, ipaddr=ip, ipport=port)
#       models = device.models
#       model_ids = [int(models[i].split("_")[1]) for i in range(len(models))]
#       device.close()
#       return model_ids
def getSignedValue(num,bitSize):
    max_val=2**bitSize
    if num > (max_val/2)-1:
        print(("signed value =",num - max_val))
        return num - max_val
    print(("signed value =",num))
    return num

def getHexFromSignedint(num,bitSize):
    max_val=2**bitSize
    rem = (max_val+num)%max_val
    return hex(rem)[2:]
def get_overall_offset_len(modelid,point,blockType,repeat_block,instanceId=0):
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    tree = ET.parse(path+'/../../gpc/TestFiles/common/Sunspec/SunspecSimulator/conf/dev_map.xml')
    root = tree.getroot()
    modelid_hex="{:04X}".format(modelid)
    print(("modelid= "+modelid_hex))
    thisModel=False
    total_offset=0
    modelInstanceCount=0
    for reg in root.iter("hreg"):
        reg_list=reg.text.split(" ")
        # print(len(reg_list))
        reg_list=[(reg_list[i]+reg_list[i+1]).upper() for i in range(0,len(reg_list),2)]
        #print(reg_list)

        if(thisModel):
            # print ("model reg : ",reg_list)
            offset_len = get_offset_and_len(modelid,point,blockType,repeat_block)
            total_offset=total_offset + int(offset_len[0])
            return total_offset
        else:
            total_offset=total_offset+len(reg_list)
        if(len(reg_list)==2):
            # print(reg_list)
            if(reg_list[0]=="5375" and reg_list[1]=="6E53"):
                continue
            if(modelid_hex==reg_list[0]):
                if instanceId == modelInstanceCount:
                    print(("model header : ",reg_list))
                    thisModel=True
                else:
                    modelInstanceCount = modelInstanceCount + 1

    return None

def get_offset_and_len_JSON(modelid,point,blockType,repeat_block=0):
	path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
	path = path+'/../../gpc/TestFiles/common/Sunspec/models/'+"model_{0:05d}.xml".format(int(modelid))
	print("get_offset_and_len_JSON : path: "+path)
	print(str(modelid)+str(point)+str(blockType)+str(repeat_block))
	tree = ET.parse(path)
	root = tree.getroot()
	sfoff=''
	ret = None
	for row in root.iter("Row"):
		if(str(point) == row.find("POINTID").text):
			if(blockType == "fixed" or (blockType == "repeating" and str(repeat_block) == row.find("RPTBLKNO").text)):
				ret=[]
				ret.append(row.find("POINTOFFSET").text)
				ret.append(row.find("POINTSIZE").text)
				ret.append(row.find("POINTTYPE").text)
				if (row.find("SFOFFSET").text == "0"):
					ret.append(0)
				else:
					sfoff = row.find("SFOFFSET").text
				break

	if(sfoff != ''):
		sfrow =  root.find("./model/Profile/Row/[POINTOFFSET='"+sfoff+"']")
		ret.append(sfrow.find("POINTID").text)
	return ret
def get_offset_and_len(modelid,point,blockType,repeat_block=0):
    filename="smdx_{0:05d}.xml".format(int(modelid))
    # print(filename)
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    tree = None
    try:
        tree = ET.parse(path+'/../../gpc/TestFiles/common/Sunspec/models/'+filename)
    except Exception as e:
        return get_offset_and_len_JSON(modelid,point,blockType,repeat_block)

    root = tree.getroot()
    # print(root)
    fixed_len=0
    offset=None
    for block in root.iter("block"):
        if "type" in block.attrib:
            if  block.attrib["type"]== "fixed":
                fixed_len=int(block.attrib["len"])
        else:
            fixed_len=int(block.attrib["len"])

    block_len=0
    for block in root.iter("block"):
        block_len=int(block.attrib["len"])
        if "type" in block.attrib:
            if block.attrib["type"] == blockType:
                for p in block.iter("point"):
                    if p.attrib["id"]==point:
                        sf = 0
                        if "sf" in p.attrib:
                            sf = p.attrib["sf"]
                        if blockType=="fixed":
                            if "len" in p.attrib:
                                return [p.attrib["offset"],p.attrib["len"],p.attrib["type"],sf]
                            else:
                                return [p.attrib["offset"],str(sunspec_types.get(p.attrib["type"])),p.attrib["type"],sf]

                        elif blockType=="repeating":
                            if "len" in p.attrib:
                                return [str(int(p.attrib["offset"])+fixed_len+(repeat_block*block_len)),p.attrib["len"],p.attrib["type"],sf]
                            else:
                                return [str(int(p.attrib["offset"])+fixed_len+(repeat_block*block_len)),str(sunspec_types.get(p.attrib["type"])),p.attrib["type"],sf]

        else:
            if "fixed" == blockType:
                for p in block.iter("point"):
                    if p.attrib["id"]==point:
                        sf = 0
                        if "sf" in p.attrib:
                            sf = p.attrib["sf"]
                        if blockType=="fixed":
                            if "len" in p.attrib:
                                return [p.attrib["offset"],p.attrib["len"],p.attrib["type"],sf]
                            else:
                                return [p.attrib["offset"],str(sunspec_types.get(p.attrib["type"])),p.attrib["type"],sf]
                        elif blockType=="repeating":
                            if "len" in p.attrib:
                                return [str(int(p.attrib["offset"])+fixed_len+(repeat_block*block_len)),p.attrib["len"],p.attrib["type"],sf]
                            else:
                                return [str(int(p.attrib["offset"])+fixed_len+(repeat_block*block_len)),str(sunspec_types.get(p.attrib["type"])),p.attrib["type"],sf]

    return None

def get_value_from_config(modelid,point,blockType,repeat_block,instanceId=0):
    offset_len=get_offset_and_len(modelid,point,blockType,repeat_block)
    print(("offset_len= ",offset_len))
    if offset_len==None:
        return None
    else:
        offset = int(offset_len[0])
        length = int(offset_len[1])
        dtype  = str(offset_len[2])
        if (offset_len[3] !=0):
            print("finding scaling factor")
            sf     = get_value_from_config(modelid,str(offset_len[3]),"fixed",repeat_block)
            if sf == None:
                sf = get_value_from_config(modelid,str(offset_len[3]),"repeating",repeat_block)
        else:
            sf=int(offset_len[3])
        print(("sf= ",sf))
    print(("offset: ",offset))
    print(("length: ", length))
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    tree = ET.parse(path+'/../../gpc/TestFiles/common/Sunspec/SunspecSimulator/conf/dev_map.xml')
    root = tree.getroot()
    modelid_hex="{:04X}".format(modelid)
    print(("modelid= "+modelid_hex))
    thisModel=False
    modelInstanceCount=0
    for reg in root.iter("hreg"):
        reg_list=reg.text.split(" ")
        # print(len(reg_list))
        reg_list=[(reg_list[i]+reg_list[i+1]).upper() for i in range(0,len(reg_list),2)]
        #print(reg_list)
        if(thisModel):
            print(("model reg : ",reg_list))
            v =''
            for i in range(offset,offset+length):
                v = v + reg_list[i]
            print(v)
            if dtype in sunspec_signedtypes :
                return getSignedValue(int(v,16),length*16) * (pow(10,sf))
            if dtype == "float32":
                floating_value=(struct.unpack('!f', bytes.fromhex(v))[0])*(pow(10,sf))
                print(type(floating_value))
                return  floating_value
            return (int(v,16))*(pow(10,sf))
            #return [reg_list[i] for i in range(offset,offset+length)]
        if(len(reg_list)==2):
            #print(reg_list)
            if(modelid_hex==reg_list[0]):
                if instanceId == modelInstanceCount:
                    print(("model header : ",reg_list))
                    thisModel=True
                else:
                    modelInstanceCount=modelInstanceCount+1

def splitHexByBytes(regs):
    ret=''
    for i in  range(0,int((len(regs))),2):
        ret = ret + regs[i:i+2]
        ret = ret + ' '
    return ret[:-1]

def check_nth_bit(num, n):
    if((num>>n)&1 == 1):
        return True
    else:
        return False

def addModelsToSimConfig_JSON(modelid):
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    path = path + '/../../gpc/TestFiles/common/Sunspec/models/'+"model_{0:05d}.xml".format(int(modelid))
    tree = ET.parse(path)
    root = tree.getroot()
    reg=''
    model_len = int(root.find("model").attrib["len"])
    for i in range(model_len):
        reg = reg + "0000"
    return model_len,reg

def addModelsToSimConfig(models,hregs,zeroes=False):

    sunspec_datatypes_size={"string":[0,"signed"], "uint16":[1,"unsigned"], "int16":[1,"signed"], "sunssf":[1,"signed"], "acc32":[2,"unsigned"], "enum16":[1,"unsigned"], "uint32":[2,"unsigned"], "bitfield16":[1,"unsigned"], "bitfield32":[2,"unsigned"], "pad":[1,"unsigned"], "int32":[2,"signed"], "enum32":[2,"unsigned"], "eui48":[3,"unsigned"], "float32":[2,"signed"], "acc64":[4,"unsigned"], "count":[1,"unsigned"], "acc16":[1,"unsigned"], "ipaddr":[2,"unsigned"], "int64":[4,"signed"], "ipv6addr":[8,"unsigned"]}
    for model in models:
        print("###############MODEL_%d############"%(model))
        hreg_header = ET.fromstring("""<hreg></hreg>""")
        hreg_body = ET.fromstring("""<hreg></hreg>""")
        filename="smdx_{0:05d}.xml".format(int(model))
        # print(filename)
        path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
        tree = None
        try:
            tree = ET.parse(path+'/../../gpc/TestFiles/common/Sunspec/models/'+filename)

            root = tree.getroot()

            # print("header=")
            # ET.dump(hregs)
            model_value=''
            point_count=0
            for block in root.iter('block'):
                no_repeat_block = 1
                if "type" in block.attrib:
                    if block.attrib["type"] == "repeating":
                        no_repeat_block=4
                        total_repeating_block=4
                        print("\t###############repeating#############")
                    else:
                        print("\t###############Fixed#############")
                else:
                    print("\t###############Fixed#############")
                for repeat_block in range(no_repeat_block):
                    print("\t\t###############block count= %d#############"%(repeat_block+1))
                    for point in block.iter("point"):
                        point_value=''
                        point_size=0
                        point_datatype = sunspec_datatypes_size[point.attrib["type"]]

                        point_count = point_count + point_datatype[0]
                        if point_datatype[0] == 0 and point.attrib["type"]=="string":
                            #print("string    "+point.attrib["id"])
                            point_count = point_count + int(point.attrib["len"])
                            for i in range(int(point.attrib["len"])):
                                point_value=point_value+'0000'
                        elif point.getchildren():
                            symbol=choice(point.getchildren())
                            if zeroes == True:
                                point_value="{:X}".format(0)
                            else:
                                point_value="{:X}".format(int(symbol.text))
                            x=(point_datatype[0]*4)-len(point_value)
                            for i in range(x):
                                point_value= '0'+point_value
                        elif point.attrib["type"]=="sunssf":
                            if zeroes == True:
                                point_value = getHexFromSignedint(randint(0,0),point_datatype[0]*16)
                            else:
                                point_value = getHexFromSignedint(randint(-10,10),point_datatype[0]*16)
                            x=(point_datatype[0]*4)-len(point_value)
                            for i in range(x):
                                point_value= '0'+point_value
                        elif point.attrib["type"]=="float32":
                            if zeroes == True:
                                point_value="{:X}".format(randint(0, 0)) #beyond 7FC00000 number will be NaN
                            else:
                                point_value="{:X}".format(randint(0, int('7F700000',16))) #beyond 7FC00000 number will be NaN
                            x=(point_datatype[0]*4)-len(point_value)
                            for i in range(x):
                                point_value= '0'+point_value
                        elif point.attrib["type"]=="Pad":
                            point_value = "0000"
                        else:
                            max_val = 2**(point_datatype[0]*16)
                            if zeroes == True:
                                point_value="{:X}".format(randint(0,0))
                            else:
                                point_value="{:X}".format(randint(0, (max_val/2)-1))
                            x=(point_datatype[0]*4)-len(point_value)
                            for i in range(x):
                                point_value= '0'+point_value
                        model_value = model_value + point_value

                        print(" \n\t\t\tpointid= "+point.attrib["id"]+' \ttype= '+point.attrib["type"]+' \tpoint_datatype =',point_datatype,' \tvalue= ',point_value, end=' ')
                        if point.attrib["type"]=="string":
                            print(' \tstring size= ',int(point.attrib["len"]), end=' ')
                    model_tag = root.find("model")
                    print("\n\t\t############block %d end#########\n"%(repeat_block+1))
                print("\n\t############block end#########\n")
        except Exception as e:
            point_count, model_value = addModelsToSimConfig_JSON(model)

        model_len_hex = "{:04X}".format(point_count)
        modelid_hex="{:04X}".format(int(model))
        hreg_header.text=splitHexByBytes(modelid_hex+model_len_hex)
        hregs.append(hreg_header)
        hreg_body.text=splitHexByBytes(model_value)
        hregs.append(hreg_body)
        # print("body=")
        # ET.dump(hregs)
        print("###############MODEL_%d end############"%(model))

def generate_sunspec_simulator_config(models,zeroes=False):
    path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    dev_map='''<mbmap>
                    <hregs>
                            <hreg>53 75 6E 53</hreg>
                    </hregs>
            </mbmap>'''
    mbmap=ET.fromstring(dev_map)
    hregs=mbmap.find("hregs")
    addModelsToSimConfig(models,hregs,zeroes)
    endModel_string="""<hreg>FF FF 00 00</hreg>"""
    endModel=ET.fromstring(endModel_string)
    hregs.append(endModel)
    # ET.dump(mbmap)

    xmlstr = minidom.parseString(ET.tostring(mbmap)).toprettyxml(indent="   ")
    with open(path+"/../../gpc/TestFiles/common/Sunspec/dev_map_generated.xml", "w") as f:
        f.write(xmlstr)
    return path+"/../../gpc/TestFiles/common/Sunspec/dev_map_generated.xml"
def get_diff_List(received_points,actual_points):
    count=1
    for received_point in received_points:
        if received_point in actual_points:
            actual_points.remove(received_point)
        else:
            print(count,".","received extra point ,","Point: ",received_point[0]," model id: ",received_point[1]," block type: ",received_point[2]," Block number: ",received_point[3])
            count = count +1
    if len(actual_points) != 0:
        for actual_point in actual_points:
            print(count,".","did not receive point ,","Point: ",actual_point[0]," model id: ",actual_point[1]," block type: ",actual_point[2]," Block number: ",actual_point[3])
            count = count +1
    if count > 1:
        return 0
    else:
        return 1

if __name__ == '__main__':
	# path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
	# print(get_offset_and_len(112,"A","fixed",0))
	# print("value= ",get_value_from_config(707,"Crv.MustTrip.Pt.V1","repeating",1))
	# print("offset = ",get_overall_offset_len(704,"PFWInjEna","fixed",-1))
	generate_sunspec_simulator_config([701,702,703,704,705,706,707,708,709,710,711,712,713,714,715],True)
	# rp = [['DA', 1, 'fixed', 0], ['Pad', 1, 'fixed', 0], ['A', 101, 'fixed', 0], ['AphA', 101, 'fixed', 0], ['AphB', 101, 'fixed', 0], ['AphC', 101, 'fixed', 0]]
	# ap= [['DA', 1, 'fixed', 0], ['Pad', 1, 'fixed', 0], ['A', 101, 'fixed', 0], ['AphA', 101, 'fixed', 0], ['AphB', 101, 'fixed', 0], ['AphC', 101, 'fixed', 0], ['A_SF', 101, 'fixed', 0]]
	# get_diff_List(rp,ap)
	# CH1N1PR25	25	Analog Output	707	0	Crv.MayTrip.Pt.V1	1	uint16	40	-1	1000	Disable	0	1	Curve voltage point as percentage.