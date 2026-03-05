import xml.etree.ElementTree as ET
from collections import OrderedDict
import requests
from requests.exceptions import HTTPError
import sys
import time

__all__ =["getConfigurationFile","getConfigurationBundle","putConfigurationFile","putConfigurationBundle","restApiApplyConfiguration"]


def getConfigurationFile(ip,port):
    url = 'http://'+ip+':'+str(port)+'/services/v1.0/configuration'
    r = requests.get(url)
    return r.status_code

def getConfigurationBundle(ip,port):
    url = 'http://'+ip+':'+str(port)+'/services/v1.0/configurationFileBundle'
    r = requests.get(url)
    return r.status_code

def putConfigurationFile(ip,port,confFile):
    url = 'http://'+ip+':'+str(port)+'/services/v1.0/configuration'
    files = {'file': open(confFile, 'rb')}
    r = requests.put(url, files=files)
    return r.status_code

def putConfigurationBundle(ip,port,ConfigBundle):
    url = 'http://'+ip+':'+str(port)+'/services/v1.0/configurationFileBundle'
    files = {'file': open(ConfigBundle, 'rb')}
    r = requests.put(url, files=files)
    return r.status_code

def restApiApplyConfiguration(ip,port):
    url = 'http://'+ip+':'+str(port)+'/services/v1.0/configuration/apply'
    r = requests.post(url)
    return r.status_code

if __name__ == '__main__':

    putConfigurationBundle("192.168.43.30",8080,"bundle.tar.gz")
    time.sleep(10)
    getConfigurationBundle("192.168.43.30",8080)
    time.sleep(10)
    applyConfiguration("192.168.43.30",8080)
