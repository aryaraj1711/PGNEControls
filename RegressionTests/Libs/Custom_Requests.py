import requests
import urllib3

# Suppress all warnings
urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)

def post_to_url(url,api,json=None,data=None,headers=None,params=None,verify=False):
    url += api
    response = requests.post(url,json=json,data=data,headers=headers,params=params,verify=verify)
    print("Response:", response.status_code, response.content)
    response.close()
    return response

def get_from_url(url,api,json=None,data=None,headers=None,params=None,verify=False):
    url += api
    response = requests.get(url,json=json,data=data,headers=headers,params=params,verify=verify)
    print("Response:", response.status_code, response.content)
    response.close()
    return response