FROM python:3.8-slim
RUN pip install --upgrade pip
ADD commandtestmbustcp.py  ./

# CMD sleep infinity
ENTRYPOINT ["python", "commandtestmbustcp.py"]
