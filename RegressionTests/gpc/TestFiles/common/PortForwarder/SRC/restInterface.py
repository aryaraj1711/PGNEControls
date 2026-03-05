import tornado.httpserver
import tornado.httpclient
import tornado.ioloop
import tornado.web
import threading
import asyncio
import time
from tornado import gen
from  globalsheader import *
import json
import os
import logging
from datetime import datetime
from types import SimpleNamespace

class setupdata():
    def __init__(self):
        self.command  = 5
        self.register = 7
        self.value = 0
        self.pause =0


class clpauseresume(tornado.web.RequestHandler):
    #@tornado.web.asynchronous
    @gen.coroutine
    def set_etag_header(self):
        pass
    @gen.coroutine
    def on_connection_close(self):
        log.debug("connection is closed")
 
    def post(self):     
        global forwardenabled                 
        func = self.get_arguments("function")
        if(len(func)> 0  and func[0] == "pause"):
            setforwardenabled(0)
        else:
            setforwardenabled(1)
        self.set_status(200)
        #self.finish(0)

class clClearwatchlist(tornado.web.RequestHandler):
    #@tornado.web.asynchronous
    @gen.coroutine
    def set_etag_header(self):
        pass
    @gen.coroutine
    def on_connection_close(self):
        log.debug("connection is closed")
 
    def post(self):                                   
        clearwatchlist()
        self.set_status(200)
 

class clClearwatchdata(tornado.web.RequestHandler):
    #@tornado.web.asynchronous
    @gen.coroutine
    def set_etag_header(self):
        pass
    @gen.coroutine
    def on_connection_close(self):
        log.debug("connection is closed")
    def post(self):                                   
        clearwatchdata()
        self.set_status(200)
 


class clstartstop(tornado.web.RequestHandler):
    #@tornado.web.asynchronous
    @gen.coroutine
    def set_etag_header(self):
        pass
    @gen.coroutine
    def on_connection_close(self):
        log.debug("connection is closed")
 
    def post(self):     
        global watchenabled                 
        func = self.get_arguments("function")
        if(len(func)> 0  and func[0] == "start"):
            
            setwatchenabled(1)
            print("Starting watch###############\n")
            print(getwatchenabled())
            print("Starting watch\n")
        else:
            print("stoping watch\n")
            setwatchenabled(0)
        self.set_status(200)
        #self.finish(0)


        
        
class clWatchList(tornado.web.RequestHandler):
    #@tornado.web.asynchronous
    @gen.coroutine
    def set_etag_header(self):
        pass
    @gen.coroutine
    def on_connection_close(self):
        log.debug("connection is closed")
    @gen.coroutine
    def get(self): 
        watchdat = getwatchdata()
        self.request.headers['Content-Type'] = 'application/x-json' 
        response = json.loads('{"watchdata":[]}')
        for watch in watchdat:  
            print(str(watch.__dict__))
            response["watchdata"].append(watch.__dict__)
        self.finish(response)
        self.set_status(200)

    def post(self):           
        jsonBody   = self.request.body
        msgData=setupdata()
        try:
            msgData = json.loads(jsonBody, object_hook=lambda d: SimpleNamespace(**d))            
            appendtowatchlist(msgData)            
        except Exception as e:            
            
            command = self.get_arguments("command")
            register = self.get_arguments("register")      
            msgData.command = command
            msgData.register = register 
            appendtowatchlist(msgData)          
        self.set_status(200)
        #self.finish(0)

class clwatchandpause(tornado.web.RequestHandler):
    #@tornado.web.asynchronous
    @gen.coroutine
    def set_etag_header(self):
        pass
    @gen.coroutine
    def on_connection_close(self):
        log.debug("connection is closed")
    @gen.coroutine
    def post(self):           
        jsonBody   = self.request.body
        msgData=setupdata()
        try:
            msgData = json.loads(jsonBody, object_hook=lambda d: SimpleNamespace(**d))            
            appendtowatchlist(msgData)            
        except Exception as e:            
            
            command = self.get_arguments("command")
            register = self.get_arguments("register")
            pause = self.get_arguments("pause")
            msgData.command = command
            msgData.register = register 
            msgData.pause = pause
            appendtowatchlist(msgData)          
        self.set_status(200)
        #self.finish(0)

class cldisconnectcount(tornado.web.RequestHandler):
    #@tornado.web.asynchronous
    @gen.coroutine
    def get(self):
        dc = getdisconnectcount()      
        self.finish(str(dc))
        self.set_status(200)


class clSetup(tornado.web.RequestHandler):
    #@tornado.web.asynchronous
    @gen.coroutine
    def set_etag_header(self):
        pass
    @gen.coroutine
    def on_connection_close(self):
        log.debug("connection is closed")
    @gen.coroutine
    def get(self):          
        self.set_status(404)

    def post(self):   
       
        global watchlist
        jsonBody   = self.request.body
        msgData=setupdata()
        try:
            msgData = json.loads(jsonBody, object_hook=lambda d: SimpleNamespace(**d))            
            watchlist.append(msgData)            
        except Exception as e:            
            
            command = self.get_arguments("commandIndex")
            register = self.get_arguments("RegisterIndex")      
            msgData.command = command
            msgData.register = register 
            watchlist.append(msgData)            
        self.set_status(200)
        #self.finish(0)
log = logging.getLogger(__name__)
root =os.path.dirname(__file__)
def startRestServer(port):    

    

    asyncio.set_event_loop(asyncio.new_event_loop())
    app1 = tornado.web.Application([
        (r'/api/setup', clSetup),
        (r'/api/watchlist', clWatchList),
        (r'/api/startstopwatch', clstartstop),
        (r'/api/clearwatchdata', clClearwatchdata),
        (r'/api/clearwatchlist', clClearwatchlist),
        (r'/api/pauseresume', clpauseresume),
        (r'/api/watchandpause', clwatchandpause),
        (r'/api/disconnectcount', cldisconnectcount),
        (r"/(.*)", tornado.web.StaticFileHandler, dict(path=root))
    ])
    #application = tornado.routing.Router()
    http_server = tornado.httpserver.HTTPServer(app1, no_keep_alive = False) #      tornado.httpserver.HTTPServer(application, no_keep_alive = True)
    http_server.listen(port)
    ioloop = tornado.ioloop.IOLoop.instance()
    log.debug("listening on [8081]\r\nPress {CTRL+C} to stop\r\n")        
    ioloop.start()