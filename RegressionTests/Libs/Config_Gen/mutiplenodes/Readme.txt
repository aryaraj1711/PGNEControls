Sample Usage 
python MultiplyNodes.py -i base.xml -c 10 -m 1-m

-i   : input xml (Base xml with channel 1 as 2030.5 Client and Channel 2 as sunspec modbus master)
-c   : total count of nodes to be present in the configuration
-m   : 1-m means one node to many and m-m is many to many 
	   mode 1-m means one sunspec node mapped to many 2030.5 nodes. By default it will be m-m where, m sunspec nodes are mapped to m 2030.5 nodes

