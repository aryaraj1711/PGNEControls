import tarfile

def extractFilefromTar(archFile,fileToBeExtracted,ExtratTo):
    my_tar = tarfile.open(archFile)
    my_tar.extract(fileToBeExtracted,ExtratTo)
    my_tar.close()

def extractFileTextFromTar(archFile,fileToBeExtracted):
    my_tar = tarfile.open(archFile)
    fp = my_tar.extractfile(fileToBeExtracted)
    if fp:
        text = fp.read()
        fp.close()
        my_tar.close()
        return text
    my_tar.close()
    return None



if __name__ == '__main__':
    pass
