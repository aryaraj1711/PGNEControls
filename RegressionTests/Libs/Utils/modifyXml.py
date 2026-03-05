
import tarfile
import os
import shutil

# =======================================================================
# Monkey patch ElementTree
# Patched so that XML attribute order is not changed in modified Config.xml
import xml.etree.ElementTree as ET1

def _preserve_attr_order_serialize_xml(write, elem, encoding, qnames, namespaces):
    tag = elem.tag
    text = elem.text
    if tag is ET1.Comment:
        write("<!--%s-->" % ET1._encode(text, encoding))
    elif tag is ET1.ProcessingInstruction:
        write("<?%s?>" % ET1._encode(text, encoding))
    else:
        tag = qnames[tag]
        if tag is None:
            if text:
                write(ET1._escape_cdata(text, encoding))
            for e in elem:
                _preserve_attr_order_serialize_xml(write, e, encoding, qnames, None)
        else:
            write("<" + tag)
            items = list(elem.items())
            if items or namespaces:
                if namespaces:
                    for v, k in sorted(list(namespaces.items()),
                                       key=lambda x: x[1]):  # sort on prefix
                        if k:
                            k = ":" + k
                        write(" xmlns%s=\"%s\"" % (
                            k.encode(encoding),
                            ET1._escape_attrib(v, encoding)
                            ))
                #for k, v in sorted(items):  # lexical order
                for k, v in items: # Monkey patch
                    if isinstance(k, ET1.QName):
                        k = k.text
                    if isinstance(v, ET1.QName):
                        v = qnames[v.text]
                    else:
                        v = ET1._escape_attrib(v, encoding)
                    write(" %s=\"%s\"" % (qnames[k], v))
            if text or len(elem):
                write(">")
                if text:
                    write(ET1._escape_cdata(text, encoding))
                for e in elem:
                    _preserve_attr_order_serialize_xml(write, e, encoding, qnames, None)
                write("</" + tag + ">")
            else:
                write(" />")
    if elem.tail:
        write(ET1._escape_cdata(elem.tail, encoding))

ET1._preserve_attr_order_serialize_xml = _preserve_attr_order_serialize_xml

from collections import OrderedDict

class OrderedXMLTreeBuilder(ET1.XMLParser):
    def _start_list(self, tag, attrib_in):
        fixname = self._fixname
        tag = fixname(tag)
        attrib = OrderedDict()
        if attrib_in:
            for i in range(0, len(attrib_in), 2):
                attrib[fixname(attrib_in[i])] = self._fixtext(attrib_in[i+1])
        return self._target.start(tag, attrib)

# =======================================================================

def _make_tarfile(output_filename, source_dir):
    with tarfile.open(output_filename, "w:gz") as tar:
        tar.add(source_dir, arcname=os.path.basename(source_dir))

def modify_xml(source_xml, destination_xml, xmltreepath, new_value):
    tree = ET1.parse(source_xml, OrderedXMLTreeBuilder())
    tree.find(xmltreepath).text = new_value
    tree.write(destination_xml)

def modify_xml_child_tags(source_xml, destination_xml, xmltreepath, childtag, new_value):
    tree = ET1.parse(source_xml, OrderedXMLTreeBuilder())
    tree.find(xmltreepath).text = new_value
    for value in tree.find(xmltreepath).iter(childtag):
        value.text=new_value
    tree.write(destination_xml)

def modify_xml_in_config_wrapper(source_wrapper, destination_wrapper, xmltreepath, new_value, ifacename):
    wrap = tarfile.open(source_wrapper)
    shutil.rmtree('./workspace', ignore_errors=True)
    os.mkdir('./workspace')
    os.chdir('./workspace')
    wrap.extractall('./wrap')
    wrap.close()
    bundle = tarfile.open('./wrap/ConfigBundle.tar.gz')
    bundle.extractall('./bundle')
    bundle.close()
    print(ifacename)
    #if ifacename != "enp0s3":
    modify_xml_child_tags("./bundle/Config.xml", "./bundle/Config.xml", './/PORTMAPPING', 'VALUE', ifacename)
    modify_xml("./bundle/Config.xml", "./bundle/Config.xml", xmltreepath, new_value)
    _make_tarfile("./newbundle.tar.gz", "./bundle/")
    shutil.copyfile("./newbundle.tar.gz", "./wrap/ConfigBundle.tar.gz")
    os.chdir('../')
    _make_tarfile(destination_wrapper, "./workspace/wrap/")

def modify_multiple_tags_in_config_wrapper(source_wrapper, destination_wrapper, tag_value_dict, ifacename):
    wrap = tarfile.open(source_wrapper)
    shutil.rmtree('./workspace', ignore_errors=True)
    os.mkdir('./workspace')
    os.chdir('./workspace')
    wrap.extractall('./wrap')
    wrap.close()
    bundle = tarfile.open('./wrap/ConfigBundle.tar.gz')
    bundle.extractall('./bundle')
    bundle.close()
    #f ifacename != "enp0s3":
    modify_xml_child_tags("./bundle/Config.xml", "./bundle/Config.xml", './/PORTMAPPING', 'VALUE', ifacename)
    for k, v in list(tag_value_dict.items()):
        modify_xml("./bundle/Config.xml", "./bundle/Config.xml", k, v)
    _make_tarfile("./newbundle.tar.gz", "./bundle/")
    shutil.copyfile("./newbundle.tar.gz", "./wrap/ConfigBundle.tar.gz")
    os.chdir('../')
    _make_tarfile(destination_wrapper, "./workspace/wrap/")


# To replace all instances of URL tag in Config.xml with value 192.168.50.22
#modify_xml_in_config_wrapper('/home/gpc/Files/IEC61850/ConfigWrapper_61850sx_01.tar.gz', '/home/gpc/Files/IEC61850/ConfigWrapper_61850sx_01_modified.tar.gz', './/URL', '192.168.100.188', 'docker0')
#modify_xml_child_tags("./bundle/Config.xml", "./bundle/Config.xml", './/PORTMAPPING', 'VALUE', 'enp0s3')

# To replace first instance using XML path
#modify_xml_in_config_wrapper('originalwrapper.tar.gz', 'new1.tar.gz', './AAA/CCC/BBB', 'NewTagValue')

#https://docs.python.org/3.6/library/xml.etree.elementtree.html?highlight=elementtree#elementtree-xpath


#modify_xml_in_config_wrapper("ConfigWrapper.tar.gz", "ConfigWrapper1.tar.gz", 'AAA/CCC/BBB', 'NewTagValue')
#modify_multiple_tags_in_config_wrapper("ConfigWrapper.tar.gz", "ConfigWrapper1.tar.gz", {'.//URL':'192.168.60.60','.//IP': '192.168.61.60'})
