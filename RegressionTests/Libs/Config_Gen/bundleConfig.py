import tarfile
import os ,inspect
import hashlib
import xml.etree.ElementTree as ET
from shutil import copyfile
import sys

path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))

def extract_tarfile(tar_file,destination_folder):
    tar = tarfile.open(tar_file)
    tar.extractall(destination_folder)
    tar.close()

def getfileHash(filename):
    hasher = hashlib.md5()
    with open(filename, 'rb') as afile:
        buf = afile.read()
        hasher.update(buf)
    return(hasher.hexdigest())
def make_tarfile(output_filename, source_dir):
    with tarfile.open(output_filename, "w:gz") as tar:
        tar.add(source_dir, arcname="")
        tar.close()
def make_bundle(output_filename, source_dir):
    with tarfile.open(output_filename, "w:gz") as tar:
        tar.add(source_dir+"ConfigBundle.tar.gz",arcname="")
        tar.add(source_dir+"Manifest.xml",arcname="")
        tar.close()
def generate_bundle(config,bundlename="ConfigWrapper.tar.gz"):
    print(path+"/ConfigBundle/Config.xml", file=sys.stderr)
    copyfile(config,path+"/ConfigBundle/Config.xml")
    strhash = getfileHash(path+"/ConfigBundle/Config.xml")
    tree = ET.parse(path+'/Manifest_bundle.xml')
    for Node in tree.iter('Entries'):
        if Node.attrib['type']=="CONF_FILE":
            Node[3].text = strhash;
            print(strhash)
            break
    tree.write(path+"/ConfigBundle/Manifest.xml");

    output_dir = path + "/output"
    
    # Create the output directory if it doesn't exist
    if not os.path.exists(output_dir):
        os.makedirs(output_dir)

    make_tarfile(path+"/output/ConfigBundle.tar.gz",path+"/ConfigBundle/")
    strhash = getfileHash(path+"/output/ConfigBundle.tar.gz")
    tree = ET.parse(path+'/Manifest.xml')
    for Node in tree.iter('Hash'):
        Node.text = strhash;
        print(strhash)
        break
    tree.write(path+"/output/Manifest.xml");
    make_tarfile(path+"/"+bundlename,path+"/output/")
    return path+"/"+bundlename
if __name__ == '__main__':
    #path = os.path.dirname(os.path.abspath(inspect.getfile(inspect.currentframe())))
    #generate_bundle()
    #copyfile(path+"/HSBConfig.xml", path+"/ConfigBundle/Config.xml")
    #generate_bundle("/HSBConfigWrapper.tar.gz")
    x=generate_bundle(path+"/../../TestFiles/common/MQTT/DNPSlave_to_MQTT_publisher.xml")
    print(x)
