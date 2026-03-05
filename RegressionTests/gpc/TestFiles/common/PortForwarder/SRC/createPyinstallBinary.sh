#!/bin/bash

pyinstaller --onefile --clean -y portFwder.py
staticx dist/portFwder ../PortForwarder/portFwder
