import zipfile
import os
import shutil
from OpenSSL import crypto

UserLicenseFileName = "UserCloudAuth.p12"
dir_path = os.path.dirname(os.path.realpath(__file__))
FileDir = os.path.join(dir_path, "../../gpc/Files")
TempDir = FileDir+"/temp/"
UserLic = TempDir+"UserLic.pem"

def getusercloudauthpem(zipFileName, passwd):
    if os.path.isdir(FileDir) and os.path.isfile(FileDir+"/"+zipFileName):
        if os.path.isdir(TempDir):
            shutil.rmtree(TempDir)
        os.mkdir(FileDir+"/temp")
        with zipfile.ZipFile(FileDir+"/"+zipFileName, 'r') as zip_ref:
            zip_ref.extractall(TempDir)
        # open it, using password. Supply/read your own from stdin.
        p12 = crypto.load_pkcs12(open(TempDir+UserLicenseFileName, 'rb').read(), passwd)
        # PEM formatted certificate
        key = crypto.dump_privatekey(crypto.FILETYPE_PEM, p12.get_privatekey())
        pem = crypto.dump_certificate(crypto.FILETYPE_PEM, p12.get_certificate())
        data = key.decode('utf-8')+ "\n" +pem.decode('utf-8')
        with open(UserLic, "w+") as text_file:
            text_file.write(data)
