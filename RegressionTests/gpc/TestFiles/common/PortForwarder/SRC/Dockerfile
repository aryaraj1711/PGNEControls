FROM python:3.8-slim-buster


RUN apt update -y --fix-missing
RUN apt install -y binutils-common
RUN apt install -y binutils
RUN python -m pip install --upgrade pip
RUN pip install pyinstaller
RUN pip install tornado

RUN apt install -y build-essential patchelf \
    && pip install staticx

WORKDIR /home/user/portforwarder

CMD ./createPyinstallBinary.sh
