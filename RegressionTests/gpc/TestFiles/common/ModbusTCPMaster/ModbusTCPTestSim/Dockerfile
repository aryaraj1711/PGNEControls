FROM python:3.8-slim
RUN pip install --upgrade pip
#RUN pip install socket
ADD testmodbusserver.py  ./

# CMD sleep infinity
ENTRYPOINT ["python", "testmodbusserver.py"]
