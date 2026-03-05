import xml.etree.ElementTree as ET
from collections import OrderedDict
import requests
from requests.exceptions import HTTPError
import sys

translation = {123: None, 125: None}

__all__ =["configureServer"]

def register_all_namespaces(filename):
    namespaces = dict([node for _, node in ET.iterparse(filename, events=['start-ns'])])
    for ns in namespaces:
        ET.register_namespace(ns, namespaces[ns])

def sendPost(elem,url):
    params={}
    data={}
    print("Hello3s")
    print(elem)
    print(elem.attrib)
    for key, value in list(elem.attrib.items()):
        print("key = " + str(key))
        print("value = " + str(value))
        params[key] = [bytes(value,'utf-8')]
    for p in elem:
        tagname=''
        value=[]
        if "type" in p.attrib and p.attrib["type"] == "attrib":
            tagname="@"+p.tag
        elif "type" in p.attrib and p.attrib["type"] == "array":
            tagname=p.tag+"[]"
        elif p.tag.startswith("{"):
            tagname = p.tag.translate(translation)
        else:
            tagname=p.tag
        if p.text:
            for val in p.text.split(","):
                value.append(bytes(val,'utf-8'))
        else:
            value.append(bytes('','utf-8'))
        data[tagname] = value
    print(params)
    print(data)
    # print >>sys.stderr,params
    # print >>sys.stderr,data
    try:
        response=requests.post(url,params=params,data=data)
        print(("url=", response.request.url))
        print(("body=", response.request.body))
        response.raise_for_status()
    except HTTPError as http_err:
        return (0,http_err)
    return (1,"success")

def configureServer(xmlfile,url):
    print(url, file=sys.stderr)
    print(xmlfile, file=sys.stderr)
    root=''
    try:
        tree = ET.parse(xmlfile)
        register_all_namespaces(xmlfile)
        print("Hello1")
        root = tree.getroot()
    except Exception as e:
        return (0,e)
    for elem in root:
        print("Hello2s")
        res=sendPost(elem,url)
        if res[0]==0:
            return (0,res[1])
    return (1,"success")

if __name__ == '__main__':
    xmlfile="../../TestFiles/common/2030.5/serverdb/2030_5_srv_Aggregator-Subscribe-FunctionSetAssignmentsList-Insertion_fsa1.xml"
    url = "http://192.168.100.113:8081/addNew"
    ret=configureServer(xmlfile,url)
    print(ret)
