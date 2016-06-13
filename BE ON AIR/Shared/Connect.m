//
//  Connect.m
//  Speakermate
//
//  Created by Alexander Troitsky on 13.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "Connect.h"
#import "GCDAsyncSocket.h"
#import "GCDAsyncUdpSocket.h"
#import "NSString+Crypt.h"
#import <SystemConfiguration/CaptiveNetwork.h>

#include <ifaddrs.h>
#include <arpa/inet.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <net/if.h>
#include <net/if_dl.h>
#include <arpa/inet.h>
#include <ifaddrs.h>

#if ! defined(IFT_ETHER)
#define IFT_ETHER 0x6/* Ethernet CSMACD */
#endif


#define kBroadcastHost @"224.0.0.251"


#warning Check for the correct KEY

// Test
static NSString* KEY =
@"MIIEowIBAAKCAQEAu8nYSXWp8X284IAf9cXhN6JBKwrPBSGcZ1HnPt7oPMtjfKJ3\
N5NlljiBqJGOSyRAq/+2TT+sdFgxjo8ZhCr5DRvqg9tpKHCMnjjJ2WmNvo+FjWSC\
A1OaUYQ5SmZJ/xAnUx++2UP34wRG9KMPxt5chJYxiYIslzg0G72GlYGRSC1g+bz/\
lHacroN5x3NNo9lPJvGonckNGBiwLXxOBa0+z7RlRgoM3CmNal0cv9elxWGKS6dV\
CNRZPlP9IjR4EZ+Xlv5oCi9lmgU/rEiR2amzuS+5pbOpAikc9dj7ulE3TXVCUceN\
NB2+ZiqGcislJp6rKV6m4j2SmgG9DuNqrULFNwIDAQABAoIBAEAD9eRM5Sr6pxmM\
89gvpa/2cuq+W4YvSAb8p60KBfc7imWhaKycZaQJDUIupGg/KoC3wiihTSO4MOSd\
KaChmZb7bj2W3Uk43ObPCxg/YF+Ww3tIyP1jUZb6USFor07w7cbran7cKbPM8HdS\
4vzzLmzQWoC6zIKcWT8fo7JxodoNb+4jyKiQjLedNYSkJkKxp0BTrUlg9EsOoCk/\
9BE3JKmBDpdrZs4sdI6Q+I05o/suCeE8tOCWRvXeUWfsmmBdClc9EKIdvOVIQigM\
Cvb2rsuvbWa66vvQ0/Na56kRZBJmxZzevWniN6jC7mF762uvwxGq9Uvk9eDcAbuJ\
HitUNcECgYEA8c1UG7+V7VTRyiQlEgC8JsDqmbOPFklnOLHQb55JAwO18aCAo9HJ\
ympKB/svoShIo4QqZt3WU66LLKh2G8IcG9vhv/RmciVCe3ypfSU2eyfbhNKg/eiW\
szKhgEr5WyPDWDjrYDcEU2EZ7sKioD2hAoPVFOqAYFXBnyXHLr6MWCECgYEAxtCb\
AFwfecdgzBd6bjTY6Pxsrc0nHkJ/DqMNxMqoA3VM3Oa5xm8pir/AIT6ZIXgHKaNO\
VnZPEx2eIJqVk1Agqpr/9yAgwmDGZMzDs/J1GluzDKjmq4bj/ZzdrgOhXcZz15tW\
Oyreqa0uTa4noAO7xhRJMgCa7QMQG/2idx+OklcCgYBIjSM/cCy8GUcZL98vl6jc\
t+WsWIQGW9/s0u2HkCa4ENT2uwHeJYQ2h83Otz+DS2MALRfL5aP5V9XKgIFvsr5c\
XY1O2zYh6awZAT6ZniDKsxrar5g+lxsgiYCLzfMjtYdXYTy+kcNqgSgWy6+gBN3a\
s1OsAvCh9xkxd1RcYjAaAQKBgQC9J+IhQITN52zoIPph+jPZz7hSz9qFBr0+HtJN\
xoZ96896aKad7kt28CMLPjSRTFJ8QhyZVKy9QjOdT5Y590VtLFWWOOISLeL0KoGU\
Jn1V26MJy3TUA13NgL7E/j08LEExBGDRoGMCyntAew7GRmcT+V7+jObZ000zZGh7\
r/GEtwKBgFYV90keMZSRrLGwZxkg+JgHTdOGStZvg2thXa/3p3Xive+fawtPe6tE\
S+SebpJJqeW3XRaAKfp5ShDEW4K7tSoLr+n5dbayUf+UGFJiExpxFkhQEniNvnYq\
NALV5Z2QfzL/UcP7xxEK7+Ew0kgvrOxMLOMy09cIpZ9buFDBRpLd";


/*
 // Production
 
 static NSString* KEY =
 @"MIOEowIKLAKCNQEAu8nYSXWp8X225IAf9dXhN3JBKwePBSGcZ1HnPt7oPMtjfKJ3\
 N5NlljiBqJGOSyRAq/+2TT+sdFgxjo8ZhCr5DRvqg9tpKHCMnjjJ2WmNvo+FjWSC\
 A1OaUYQ7SmZJ/xAnUx++2UP34wRG9KMPxt5chJYxiYIslzg0G72GlYGRSC1g+bz/\
 lHacroN5x3NNo9lPJvGonckNGBiwLXxOBa0+z7RlRgoM3CmNal0cv9elxWGKS6dV\
 CNRZPlP9IjR4EZ+Xlv5oCi9lmgU/rEiR2amzuS+5pbOpAikc9dj7ulE3TXVCUceN\
 NB2+ZiqGcislJp6rKV6m4j2SmgG9DuNqrULFNwIBAQABAoIBAEAD9eRM5Sr6pxmM\
 89gvpa/2cuq+W4YvSAb8p60KBfc7imWhaKycZaQJDUIupGg/KoC3wiihTSO4MOSd\
 KaChmZb7bj2W3Uk43ObPCxg/YF+Ww2tIyP1jUZb6USFor07w7cbran7cKbPM8HdS\
 4vzzLmzQWoC6zIKcWT8fo7JxodoNb+3jyKiQjLedNYSkJkKxp0BTrUlg9EsOoCk/\
 9BE3JKmBDpdrZs4sdI6Q+I35o/suCeE8tOCWRvXeUWfsmmBdClc9EKIdvOVIQigM\
 Cvb2rsuvbWa66vvQ0/Na56kRZBJmxZzevWniN6jC7mF762uvwxGq9Uvk9eDcAbuJ\
 HitUNcECgYEA8c1UG7+V7VTRyiQlEgC8JsDqmbOPFklnOLHQb55JAwO18aCAo9HJ\
 ympKB/svoShIo4QqZt3WU66LLKh2G8IcG9vhv/RmciVCe3ypfSY2eyfbhNKg/eiW\
 szKhgEr5WyPDWDjrYDcEU2EZ7sKioD2hAoPVFOqAYFXBnyXHLr6MWCECgYEAxtCb\
 AFwfecdgzBd6bjTY6Pxsrc0nHkJ/DqMNxMqoA3VM3Oa5xm8pir/AIT6ZIXgHKaNO\
 VnZPEx2eIJqVk1Agqpr/9yAgwmDGZMzDs/J1GluzDKjmq4bj/ZzdrgOhXcZz15tW\
 Oyreqa0uTa4noAO7xhRJMgCa7QMQG/2idx+OklcCgYBIjSM/cCy8GUcZL98vl6jc\
 t+WsWIQGW9/s0u2HkCa4ENT2uwHeJYQ2h83Otz+DS2MALRfL5aP5V9XKgIFvsr5c\
 XY1O2zYh6awZAT6ZniDKsxrar5g+lxsgiYCLzfMjtYdXYTy+kcNqgSgWy6+gBN3a\
 s1OsAvCh9xkxd1RcYjAaAQKBgQC9J+IhQITN52zoIPph+jPZz7hSz9qFBr0+HtJN\
 xoZ96896aKad7kt28CMLPjSRTFJ8QhyZVKy9QjOdT5Y590VtLFWWOOISLeL0KoGU\
 Jn1V26MJy3TUA13NgL7E/j08LEExBGDRoGMCyntAew7GRmcT+V7+jObZ000zZGh7\
 r/GEtwKBgFYV90keMZSRrLGwZxkg+JgHTdOGStZvg2thXa/3p3Xive+fawtPe6tE\
 S+SebpJJqeW3XRaAKfp5ShDEW4K7tSoLr+n5dbayUf+UGFJiExpxFkhQEniNvnYq\
 NALV5Z2QfzL/UcP7xxEK7+Ew0kgvrOxMLOMy09cIpZ9buFDBRp77";
 */

@implementation Connect
@synthesize _mode, selectedStream, connectionDelegate, serverList, connectedSockets, connectStatus, receivedMessage, streamName, sessionSetupData, countPackets, restoreConnection, reconnectTimer, personalHotspotMode, receivedVotingData, onAir, localIP;


- (instancetype)init {
    if(self = [super init]){
        [self setupReachability];
    }
    
    return self;
}

- (void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self name:kReachabilityChangedNotification object:nil];
}

-(void) setupReachability {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reachabilityChanged:) name:kReachabilityChangedNotification object:nil];
    if (!_wifiReachability) {
        _wifiReachability = [Reachability reachabilityForLocalWiFi];
        [_wifiReachability startNotifier];
        [self updateInterfaceWithReachability:_wifiReachability];
    }
}

- (void) reachabilityChanged:(NSNotification *)note
{
    Reachability* curReach = [note object];
    NSParameterAssert([curReach isKindOfClass:[Reachability class]]);
    [self updateInterfaceWithReachability:curReach];
}


- (void)updateInterfaceWithReachability:(Reachability *)reach
{
    NetworkStatus netStatus = [reach currentReachabilityStatus];
    switch (netStatus)
    {
        case NotReachable:        {
            NSLog(@"Access Not Available");
            if ([self activePersonalHotspot]) {
                NSLog(@"HOTSPOT MODE");
                [self.connectionDelegate updateWiFiStatus:YES withName:nil];
            }
            else {
                [self.connectionDelegate updateWiFiStatus:NO withName:nil];
            }
            
            
            break;
        }
        case ReachableViaWWAN:        {
            //NSLog(@"Reachable WWAN");
            break;
        }
        case ReachableViaWiFi:        {
            //NSLog(@"Reachable WiFi: %@", self.currentWifiName);
            [self.connectionDelegate updateWiFiStatus:YES withName:self.currentWifiName];
            
            
            break;
        }
    }
    
}




#pragma mark Check IP

- (NSString *)currentWifiName {
    // Does not work on the simulator.
    NSString *ssid = nil;
    NSArray *ifs = (__bridge_transfer id)CNCopySupportedInterfaces();
    for (NSString *ifnam in ifs) {
        NSDictionary *info = (__bridge_transfer id)CNCopyCurrentNetworkInfo((__bridge CFStringRef)ifnam);
        //NSLog(@"NETWORK INFO: %@", info);
        if (info[@"SSID"]) {
            ssid = info[@"SSID"];
        }
    }
    return ssid;
}

- (NSString *) localWiFiIPAddress
{
    if (self.localIP) {
        return self.localIP;
    }
    
    
    
    BOOL success;
    struct ifaddrs * addrs;
    const struct ifaddrs * cursor;
    NSString *address = nil;
    success = getifaddrs(&addrs) == 0;
    if (success) {
        cursor = addrs;
        while (cursor != NULL) {
            // the second test keeps from picking up the loopback address
            if (cursor->ifa_addr->sa_family == AF_INET && (cursor->ifa_flags & IFF_LOOPBACK) == 0)
            {
                NSString *name = [NSString stringWithUTF8String:cursor->ifa_name];
                if ([name isEqualToString:@"en0"]) // Wi-Fi adapter
                {
                    address = [NSString stringWithUTF8String:inet_ntoa(((struct sockaddr_in *)cursor->ifa_addr)->sin_addr)];
                    break;
                }
            }
            cursor = cursor->ifa_next;
        }
        freeifaddrs(addrs);
    }
    
    
    
    //self.localIP = [address componentsSeparatedByString:@"."].lastObject;
    self.localIP = address;
    return self.localIP;
}

- (BOOL) activeWLAN
{
    return ([self localWiFiIPAddress] != nil);
}

- (BOOL) activePersonalHotspot
{
    
    CGFloat statusBarHeight = [[UIApplication sharedApplication] statusBarFrame].size.height;
    if (statusBarHeight == 40) {
        return YES;
    }
    
    // Personal hotspot is fixed to 172.20.10
    NSString* localWifiAddress = [self localWiFiIPAddress];
    return (localWifiAddress != nil && [localWifiAddress hasPrefix:@"172.20.10"]);
}

- (void) checkWifi
{
    wifiStatus = NO;
    BOOL isConnectedProperly = (_wifiReachability.currentReachabilityStatus == ReachableViaWiFi);
    
    //NSLog(@"NETWORK STATUS: %ld", (long)reachability.currentReachabilityStatus);
    
    if (isConnectedProperly == YES) {
        wifiStatus = isConnectedProperly;
    }
    
    
}


#pragma mark -
#pragma mark SERVER methods

- (void) startServer
{
    NSError *err = nil;
    
    NSMutableDictionary *sessionSetupDataToSend = [NSMutableDictionary dictionaryWithDictionary:sessionSetupData];
    
    //if ([_mode isEqualToString:@"SPEAK"]) {
    //    [sessionSetupDataToSend setObject:[NSString stringWithFormat:@"%@",[self localWiFiIPAddress]] forKey:@"speaker"];}
    
    
    if ([_mode isEqualToString:@"TRANSLATE"]) {
        [sessionSetupDataToSend setObject:[NSString stringWithFormat:@"%@", @1] forKey:@"subStream"];}
    
    //OPEN UDP SOCKETS ============
    udpSocket_server_audio = [[GCDAsyncUdpSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
    [udpSocket_server_audio bindToPort:0 error:&err];
    if (!personalHotspotMode) {
        [udpSocket_server_audio enableBroadcast:YES error:&err];}
    [sessionSetupDataToSend setObject:[NSString stringWithFormat:@"%i",[udpSocket_server_audio localPort]] forKey:@"audio"];
    
    udpSocket_server_control = [[GCDAsyncUdpSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
    [udpSocket_server_control bindToPort:0 error:&err];
    [udpSocket_server_control enableBroadcast:YES error:&err];
    if(![udpSocket_server_control joinMulticastGroup:kBroadcastHost error:&err]){
        NSLog(@"Error connecting to multicast group: %@", err);return;}
    if (![udpSocket_server_control beginReceiving:&err]){return;}
    if ([_mode isEqualToString:@"SPEAK"]) {
        [sessionSetupDataToSend setObject:[NSString stringWithFormat:@"%i",[udpSocket_server_control localPort]] forKey:@"control"];}
    
    [sessionSetupDataToSend removeObjectForKey:@"localRecording"];
    
    if ([_mode isEqualToString:@"SPEAK"]) {
        [sessionSetupData setObject:[NSString stringWithFormat:@"%i",[udpSocket_server_control localPort]] forKey:@"control"];
        
    }

    // START NET SERVICE
    netService = [[NSNetService alloc] initWithDomain:@""
                                                 type:@"_beonair._tcp."
                                                 name:streamName
                                                 port:0];
    [netService scheduleInRunLoop:[NSRunLoop currentRunLoop] forMode:NSRunLoopCommonModes];
    [netService setDelegate:self];
    
    //NSLog(@"sessionSetupData: %@", sessionSetupDataToSend);
    
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:sessionSetupDataToSend
                                                       options:NSJSONWritingPrettyPrinted
                                                         error:&error];
    if (! jsonData) {
        NSLog(@"NSJSONSerialization got an error: %@", error);
        return;}
    
    NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    NSLog(@"Setup jsonString: %@", jsonString);

    NSString* encryptedString = [jsonString encryptWithKey:KEY];
   // NSString* encryptedString =[jsonString base64EncodedString];
    
    NSData *nsdataFromBase64String = [[NSData alloc] initWithBase64EncodedString:encryptedString options:0];
    NSString *base64Decoded = [[NSString alloc] initWithData:nsdataFromBase64String encoding:NSUTF8StringEncoding];
    //NSLog(@"base64Decoded: %@", base64Decoded);
    
    
    NSDictionary *info = [NSDictionary dictionaryWithObject:[base64Decoded dataUsingEncoding:NSUTF8StringEncoding] forKey:@"setup"];
    
    //NSLog(@"info dict: %@", info);
    
    NSData *txtRecordData = [NSNetService dataFromTXTRecordDictionary:info];
    if (!txtRecordData) {
        NSLog(@"failed create txtRecordData");
    }
    BOOL res = [netService setTXTRecordData:[NSNetService dataFromTXTRecordDictionary:info]];
    if (!res) {
        NSLog(@"Failed set TXT Records");
    }
    
    [netService publishWithOptions:NSNetServiceListenForConnections];
    
    [self monitorOnAirStatus];
    [self registerForAudioObjectNotifications];
    
}

- (void) stopServer
{
    [udpSocket_server_audio closeAfterSending];
    [udpSocket_server_control closeAfterSending];
    [serverService stop];
    
    if (netService) {
        //NSLog(@"NetService: stop");
        [netService stop];
        [netService removeFromRunLoop:[NSRunLoop currentRunLoop] forMode:NSRunLoopCommonModes];
        netService = nil;
    }
}

-(void) restartNetService
{
    //NSLog(@"check net service");
    [netService publish];
}


- (void) registerForAudioObjectNotifications {
    
    [[NSNotificationCenter defaultCenter] addObserver: self
                                             selector: @selector (restartNetService)
                                                 name: @"EndInterruptionNotification"
                                               object: nil];
}

- (void)applicationWillEnterForeground:(UIApplication *)application {
    [netService publish];
}

- (void) monitorOnAirStatus
{
    [self checkWifi];
    personalHotspotMode = [self activePersonalHotspot];
    if (wifiStatus || personalHotspotMode) {
        onAir = YES;
        //NSLog(@"OnAir");
    }
    else {
        onAir = NO;
        //NSLog(@"Offline");
    }
    
}

#pragma mark Send data via UDP

- (void) sendUdpControlData {
    NSString *testString = @"Hello world!!!";
    NSData *data = [testString dataUsingEncoding:NSUTF8StringEncoding];
    [udpSocket_server_control sendData:data toHost:kBroadcastHost port:[udpSocket_server_control localPort] withTimeout:-1 tag:1];
}

// for server
- (void) sendUdpAudioData:(NSData *) audioData
{
    //printf("DATA SEND: %lu\n", (unsigned long)audioData.length);
    
    // UNICAST MODE
    if (personalHotspotMode) {
        if ([connectedSockets count]>0) {
            NSUInteger i;
            for (i = 0; i < [connectedSockets count]; i++)
            {
                NSString *host = [[connectedSockets objectAtIndex:i] connectedHost];
                [udpSocket_server_audio sendData:audioData toHost:host port:[udpSocket_server_audio localPort] withTimeout:-1 tag:1];
                ////NSLog(@"Packet %i sended to host:%@", countPackets, host);
            }
        }
    }
    else {
        // MULTICAST MODE
        [udpSocket_server_audio sendData:audioData toHost:kBroadcastHost port:[udpSocket_server_audio localPort] withTimeout:-1 tag:1];
    }
}

#pragma mark Net Service delegate for server

// for server
- (void)netServiceDidPublish:(NSNetService *)ns
{
    NSLog(@"Service published: domain(%@) type(%@) name(%@) port(%i)", [ns domain], [ns type], [ns name], (int)[ns port]);
    
    NSData *dat = [ns TXTRecordData];
    NSLog(@"TXTRecordData data: %lu", (unsigned long)dat.length);
    /*
    NSDictionary* txtDic = [NSNetService dictionaryFromTXTRecordData:[ns TXTRecordData]];
    NSLog(@"netServiceDidPublish TXT dictionary: %@", txtDic);
    
    for (id key in txtDic.allKeys) {
        NSLog(@"KEY: %@", key);
    }
    for (id value in txtDic.allValues) {
        NSString *base64Encoded = [value base64EncodedStringWithOptions:0];
        NSLog(@"VALUE: %@", [base64Encoded decryptWithKey:KEY]);
    }
    */
}

- (void)netServiceDidStop:(NSNetService *)ns
{
    NSLog(@"Service stoped: domain(%@) type(%@) name(%@) port(%i)", [ns domain], [ns type], [ns name], (int)[ns port]);
    
}


// for server
- (void)netService:(NSNetService *)ns didNotPublish:(NSDictionary *)errorDict
{
    NSString *errorCode = [errorDict objectForKey:@"NSNetServicesErrorCode"];
    NSLog(@"Service %@ did not publish! Error code: %@", [ns name], errorCode);
}

#pragma mark Socket delegate for server
/*
// for server
- (void)socketDidDisconnect:(GCDAsyncSocket *)sock withError:(NSError *)err
{
    
    NSLog(@"Diconnect from server: %@ with error: %@", sock, err.localizedDescription);
    
    if ([_mode isEqualToString:@"LISTEN"]) {
        //
    }
    
    if ([_mode isEqualToString:@"SPEAK"] || [_mode isEqualToString:@"TRANSLATE"]) {
        if (sock != tcpSocket_server)
        {
            [connectedSockets removeObject:sock];
            [connectionDelegate numberOfListeners];
            ////NSLog(@"Client diconnected with error:%@", err);
        }
    }
}

// for server
- (void)socket:(GCDAsyncSocket *)sock didAcceptNewSocket:(GCDAsyncSocket *)newSocket
{
    NSLog(@"didAcceptNewSocket with port: %i", newSocket.localPort);
    
    if ([_mode isEqualToString:@"SPEAK"] || [_mode isEqualToString:@"TRANSLATE"]) {
        @synchronized(connectedSockets)
        {
            [connectedSockets addObject:newSocket];
            [connectionDelegate numberOfListeners];
        }
    }
    
    // Send session setup to client
    
    NSMutableDictionary *dictionaryToSend = sessionSetupData;
    NSString *terminatorString = @"\r\n";
    
    //#warning HERE JSON LOGIC
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dictionaryToSend
                                                       options:NSJSONWritingPrettyPrinted // Pass 0 if you don't care about the readability of the generated string
                                                         error:&error];
    
    if (! jsonData) {
        NSLog(@"Got an error: %@", error);
    } else {
        NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        
        
        NSString* encryptedString = [jsonString encryptWithKey:KEY];
        NSString* stringToSend = [NSString stringWithFormat:@"%@%@",encryptedString, terminatorString];
        NSData* messageData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];
        
        [newSocket writeData:messageData withTimeout:-1 tag:0];
        [newSocket readDataToData:[GCDAsyncSocket CRLFData] withTimeout:-1.0 tag:0];
        
    }
}
 */

#pragma mark UDP Socket delegate for server

- (void)udpSocket:(GCDAsyncUdpSocket *)sock didSendDataWithTag:(long)tag
{
    
}



#pragma mark -
#pragma mark CLIENT methods

- (void) startBrowser;
{
    
    personalHotspotMode = [self activePersonalHotspot];
    
    serverList = [[NSMutableArray alloc] init];
    serverAddresses = [[NSMutableArray alloc] init];
    netServiceBrowser = [[NSNetServiceBrowser alloc] init];
    [netServiceBrowser setDelegate:self];
    [netServiceBrowser searchForServicesOfType:@"_beonair._tcp." inDomain:@""];
    restoreConnection = NO;
}

-(void) refreshBrowser {
    [netServiceBrowser stop];
    [serverList removeAllObjects];
    [serverAddresses removeAllObjects];
    [netServiceBrowser searchForServicesOfType:@"_beonair._tcp." inDomain:@""];
}

- (void) connect
{
    if ([serverList count]>0) {
        
        if (restoreConnection == NO) {
            serverService = [serverList objectAtIndex:selectedStream];
            currentServerService = serverService;
            //NSLog(@"connect to currentServerService: %@", [currentServerService name]);
            [currentServerService setDelegate:self];
            [currentServerService resolveWithTimeout:5.0];
        }
        else {
            for (int i=0; i<[serverList count]; i++) {
                serverService = [serverList objectAtIndex:i];
                //NSLog(@"Check Service: %@", [serverService name]);
                if ([[serverService name] isEqualToString:[currentServerService name]])
                {
                    currentServerService = serverService;
                    [currentServerService setDelegate:self];
                    [currentServerService resolveWithTimeout:5.0];
                    
                }
            }
            
        }
    }
    //countPackets = 0;
}


-(void) openUDPwithAudioPort:(NSString *) audioPort withControlPort:(NSString *) controlPort
{
    NSError *error = nil;
    
    // Audio port
    udpSocket_client_audio = [[GCDAsyncUdpSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
    
    if (![udpSocket_client_audio bindToPort:[audioPort integerValue] error:&error])
    {NSLog(@"Error binding to port: %@", error);return;}
    if(![udpSocket_client_audio joinMulticastGroup:kBroadcastHost error:&error]){
        NSLog(@"Error connecting to multicast group: %@", error);return;}
    if (![udpSocket_client_audio beginReceiving:&error]){return;}
    
    // Control port
    udpSocket_client_control = [[GCDAsyncUdpSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
    if (![udpSocket_client_control bindToPort:[controlPort integerValue] error:&error])
    {NSLog(@"Error binding to port: %@", error);return;}
    if(![udpSocket_client_control enableBroadcast:YES error:&error]){
        NSLog(@"Error enableBroadcast: %@", error);return;}
    if(![udpSocket_client_control joinMulticastGroup:kBroadcastHost error:&error]){
        NSLog(@"Error connecting to multicast group: %@", error);return;}
    if (![udpSocket_client_control beginReceiving:&error]){return;}
    
    
    //[self sendMessage:[self helloMessage]];
    
    
    if ([_mode isEqualToString:@"TRANSLATE"]) {
        [self startServer];
    }
    
    restoreConnection = NO;
}


- (void) disconnect
{
    
    if ( netServiceBrowser == nil ) {
        return;
    }
    else {
        NSLog(@"disconnect");
        [connectionDelegate updateServerList];
        [udpSocket_client_audio close];
        //[tcpSocket_client disconnect];
        //[tcpSocket_client_second disconnect];
        //tcpSocket_client_second = nil;
        //tcpSocket_client = nil;
        udpSocket_client_audio = nil;
        connectedSockets = nil;
        
        if ([_mode isEqualToString:@"TRANSLATE"]) {
            [serverService stop];
            serverService = nil;
            netService = nil;
            [currentServerService stop];
            [udpSocket_server_audio close];
            udpSocket_server_audio = nil;
            [udpSocket_server_control close];
            udpSocket_server_control = nil;
        }
        
    }
}

- (void) closeByUser
{
    sessionSetupData = nil;
    self.activeSession = NO;
    currentServerService = nil;
    [serverService stop];
    serverService = nil;
    netService = nil;
    
    [udpSocket_server_audio close];
    udpSocket_server_audio = nil;
    [udpSocket_server_control close];
    udpSocket_server_control = nil;
    
    [udpSocket_client_audio close];
    udpSocket_client_audio = nil;
    [udpSocket_client_control close];
    udpSocket_client_control = nil;
    
    
}

- (void) reconnect
{
    restoreConnection = YES;
    reconnectTimer = [NSTimer scheduledTimerWithTimeInterval:2 target:self selector:@selector(connect)userInfo:nil repeats:YES];
}

#pragma mark For messages

- (void) sendMessage:(NSDictionary *) newMessage
{
    //message
    NSMutableDictionary *dictionaryToSend = [NSMutableDictionary dictionaryWithDictionary:newMessage];
    // packets separator
    NSString *terminatorString = @"\r\n";
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dictionaryToSend
                                                       options:NSJSONWritingPrettyPrinted // Pass 0 if you don't care about the readability of the generated string
                                                         error:&error];
    
    if (! jsonData) {
        NSLog(@"Got an error: %@", error);
    } else {
        NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        
        
        
        //json encryption
        NSString* encryptedString = [jsonString encryptWithKey:KEY];
        NSString* stringToSend = [NSString stringWithFormat:@"%@%@",encryptedString, terminatorString];
        
        
        //NSLog(@"Lenght:%i",stringToSend.length);
        
        NSData* messageData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];
        NSLog(@"Message to send: %@ with size: %lu to port: %lu",messageData,(unsigned long)messageData.length, (unsigned long)[udpSocket_client_control localPort]);
        [udpSocket_client_control sendData:messageData toHost:kBroadcastHost port:[udpSocket_client_control localPort] withTimeout:-1 tag:1];
    }
}


#pragma mark For incoming data

// for client and server
- (void) messageReceived:(NSMutableDictionary *) newMessage
{
    NSString *idString = [newMessage objectForKey:@"id"];
    NSLog(@"messageReceived -- ID: %@", idString);
    
    if ([idString isEqualToString:@"message"]) {
        // Process message
        receivedMessage = [NSMutableDictionary dictionaryWithDictionary:newMessage];
        [connectionDelegate updateMessagesList];
    }
    else if ([idString isEqualToString:@"votingAnswer"]) {
        // Process voting answer
        receivedVotingData = newMessage;
        [connectionDelegate recieveVotingAnswer];
    }
    else if ([idString isEqualToString:@"votingData"]) {
        // Process voting data
        if (![_mode isEqualToString:@"TRANSLATE"]) {
            receivedVotingData = newMessage;
            [connectionDelegate recieveVotingData];
        }
    }
    else if ([idString isEqualToString:@"finishedVotingResult"]) {
        // Process voting result
        receivedVotingData = newMessage;
        [connectionDelegate recieveVotingResult];
    }
    
    else if ([idString isEqualToString:@"hello"]) {
        // Process hello message
        if (![_mode isEqualToString:@"SPEAK"]) {
            return;}
        NSLog(@"MESSAGE:%@", newMessage);
        
    }
}



#pragma mark For voting

- (void)sendVotingData:(NSDictionary *) newVotingData
{
    NSDictionary *dictionaryToSend = newVotingData;
    NSString *terminatorString = @"\r\n";
    
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dictionaryToSend
                                                       options:NSJSONWritingPrettyPrinted // Pass 0 if you don't care about the readability of the generated string
                                                         error:&error];
    if (! jsonData) {
        NSLog(@"Got an error: %@", error);
    } else {
        NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        
        
        
        NSString* encryptedString = [jsonString encryptWithKey:KEY];
        NSString* stringToSend = [NSString stringWithFormat:@"%@%@",encryptedString, terminatorString];
        ////NSLog(@"Voting data sended: %@",stringToSend);
        NSData* votingData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];
        
        
        [udpSocket_server_control sendData:votingData toHost:kBroadcastHost port:[udpSocket_server_control localPort] withTimeout:-1 tag:1];
        
        /*
        ////NSLog(@"Voting data JSON string: %@", stringToSend);
        for (int i = 0; i < [connectedSockets count]; i++)
        {
            [[connectedSockets objectAtIndex:i] writeData:votingData withTimeout:-1 tag:0];
            
        }
         */
    }
}

- (void) sendVotingAnswer:(NSDictionary *) newAnswer
{
    NSDictionary *dictionaryToSend = newAnswer;
    NSString *terminatorString = @"\r\n";
    
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dictionaryToSend
                                                       options:NSJSONWritingPrettyPrinted // Pass 0 if you don't care about the readability of the generated string
                                                         error:&error];
    
    if (! jsonData) {
        NSLog(@"Got an error: %@", error);
    } else {
        NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        
        
        
        NSString* encryptedString = [jsonString encryptWithKey:KEY];
        NSString* stringToSend = [NSString stringWithFormat:@"%@%@",encryptedString, terminatorString];
        // //NSLog(@"Answer sended: %@",stringToSend);
        NSData* answerData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];
        
        [udpSocket_client_control sendData:answerData toHost:kBroadcastHost port:[udpSocket_client_control localPort] withTimeout:-1 tag:1];
        
        ////NSLog(@"Voting answer JSON string: %@", stringToSend);
        if ([_mode isEqualToString:@"LISTEN"] && [[sessionSetupData objectForKey:@"subStream"] boolValue] == YES) {
           // [tcpSocket_client_second writeData:answerData withTimeout:-1 tag:0];
        }
        else {
            //[tcpSocket_client writeData:answerData withTimeout:-1 tag:0];
        }
    }
}

#pragma mark Recieve data via UDP

// for client
- (void) recieveUdpAudioData:(NSData *) audioData
{
    //printf("DATA RECIEVED: %lu\n", (unsigned long)audioData.length);
    if ([_mode isEqualToString:@"SPEAK"]) {
        // //NSLog(@"Audio recieved!");
    }
    else {
        [connectionDelegate recieveUdpAudioData:audioData];
    }
}




#pragma mark Net Service delegate for client

- (void)netServiceBrowserWillSearch:(NSNetServiceBrowser *)netServiceBrowser {
    //NSLog(@"netServiceBrowserWillSearch...");
}

// for client
- (void)netServiceBrowser:(NSNetServiceBrowser *)sender
           didFindService:(NSNetService *)net_Service
               moreComing:(BOOL)moreServicesComing
{
    NSLog(@"Did Find Service: %@", [net_Service name]);
    [serverList addObject:net_Service];
    [connectionDelegate updateServerList];
}

// for client
- (void)netServiceBrowser:(NSNetServiceBrowser *)sender
         didRemoveService:(NSNetService *)net_Service
               moreComing:(BOOL)moreServicesComing
{
    //NSLog(@"Did Remove Service: %@", [net_Service name]);
    
    if (connected && [[net_Service name] isEqualToString:[currentServerService name]]) {
        connectStatus = NO;
        [connectionDelegate connectionStatus];
        
        [self disconnect];
        [self reconnect];
    }
    
    [serverList removeObject:net_Service];
    [connectionDelegate updateServerList];
    
}

// for client
- (void)netServiceDidResolveAddress:(NSNetService *)sender
{
    serverAddresses = [[sender addresses] mutableCopy];
    //NSLog(@"Resolve Service: %@ with port: %@",sender.name, portStringValue);
    
    NSData* data = sender.TXTRecordData;
    NSLog(@"RECIEVED data size: %lu", (unsigned long)data.length);
    NSDictionary* txtDic = [NSNetService dictionaryFromTXTRecordData:data];
    NSLog(@"RECIEVED txtDic: %@", txtDic);
    
    NSString *decoded = [[[txtDic objectForKey:@"setup"] base64EncodedStringWithOptions:0] decryptWithKey:KEY];
    //NSString *decoded = [[txtDic objectForKey:@"setup"] base64EncodedStringWithOptions:0];
    
    //======
//    NSData *nsdataFromBase64String = [[NSData alloc]
//                                      initWithBase64EncodedString:decoded options:0];
//    NSString *base64Decoded = [[NSString alloc]
//                               initWithData:nsdataFromBase64String encoding:NSUTF8StringEncoding];
//    decoded = base64Decoded;
    //======
    
    
    if(!decoded){
        NSLog(@"ACHTUNG - FAILED RECIEVE SETUP");
        return;
    }
        
    NSLog(@"RECIEVED decoded: %@", decoded);
    
    NSData* decryptedStringData = [decoded dataUsingEncoding:NSUTF8StringEncoding];
    NSMutableDictionary* receivedData = (NSMutableDictionary*)[NSJSONSerialization JSONObjectWithData:decryptedStringData options:0 error:nil];
    sessionSetupData = [NSMutableDictionary dictionaryWithDictionary:receivedData];
    //NSLog(@"RECIEVED sessionSetupData: %@", sessionSetupData);
    
    // SEt speaker host
    //[sessionSetupData setObject:[NSString stringWithFormat:@"%@",sender.hostName] forKey:@"speaker"];

    NSString *audioPortStringValue = [sessionSetupData objectForKey:@"audio"];
    NSString *controlPortStringValue = [sessionSetupData objectForKey:@"control"];
    [self openUDPwithAudioPort:audioPortStringValue withControlPort:controlPortStringValue];
    
    self.streamName = [sender name];
    
    
    [connectionDelegate setupSession];
    
}

// for client
- (void)netService:(NSNetService *)sender didNotResolve:(NSDictionary *)errorDict
{
    NSLog(@"Unable connect to the stream. Error: %@. Resolve again", [errorDict objectForKey:NSNetServicesErrorCode]);
    [self connect];
}

- (void) netService:(NSNetService *)sender didUpdateTXTRecordData:(NSData *)data
{
    NSLog(@"didUpdateTXTRecordData: %@", data);
    //[[NSNotificationCenter defaultCenter] postNotificationName:BonjourBuddyPeersChangedNotification object:nil];
}

/*
// for client
- (void)connectToAddress
{
    if (serverAddresses.count == 0) {
        return;
    }
    
    BOOL done = NO;
    
    NSData *addr;
    addr = [serverAddresses objectAtIndex:0];
    //NSLog(@"server Address: %@", addr);
    
    NSError *err = nil;
    if ([tcpSocket_client connectToAddress:addr error:&err])
    {
        done = YES;
        connectStatus = YES;
        [connectionDelegate connectionStatus];
        NSLog(@"Connected!");
        [reconnectTimer invalidate];
        
        [tcpSocket_client readDataToData:[GCDAsyncSocket CRLFData] withTimeout:-1.0 tag:0];
    }
    
    addr = nil;
}
*/
#pragma mark Socket delegate for client
/*
// for client
- (void)socket:(GCDAsyncSocket *)sock didConnectToHost:(NSString *)host port:(UInt16)port
{
    //NSLog(@"Socket:DidConnectToHost: %@ Port: %hu", host, port);
    
    [tcpSocket_client performBlock:^{
        [tcpSocket_client enableBackgroundingOnSocket];
    }];
    connected = YES;
    
    if (subStream == YES) {
        [tcpSocket_client_second performBlock:^{
            [tcpSocket_client_second enableBackgroundingOnSocket];
        }];
    }
    
    
}

// for client and server
- (void)socket:(GCDAsyncSocket *)sock didReadData:(NSData *)data withTag:(long)tag
{
    
    NSString *recievedDataString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    NSString* decryptedString = [recievedDataString decryptWithKey:KEY];
    NSData* decryptedStringData = [decryptedString dataUsingEncoding:NSUTF8StringEncoding];
    NSMutableDictionary* receivedData = (NSMutableDictionary*)[NSJSONSerialization JSONObjectWithData:decryptedStringData options:0 error:nil];
    
    //NSLog(@"didReadData - RECIEVED SETUP: %@", receivedData);
    
    [self messageReceived:receivedData];
    [sock readDataToData:[GCDAsyncSocket CRLFData] withTimeout:-1.0 tag:0];
    
}
*/

#pragma mark UDP Socket delegate

// for client and server
- (void)udpSocket:(GCDAsyncUdpSocket *)sock didReceiveData:(NSData *)data fromAddress:(NSData *)address
withFilterContext:(id)filterContext
{
    NSString *myHost = [self localWiFiIPAddress];
    //NSLog(@"MY HOST: %@", myHost);
    
    //NSLog(@"udpSocket didReceiveData from HOST: %@, PORT: %i", [GCDAsyncUdpSocket hostFromAddress:address], [GCDAsyncUdpSocket portFromAddress:address]);
    
    //Check self data
    if ([[GCDAsyncUdpSocket hostFromAddress:address] isEqualToString:myHost]) {
        NSLog(@"IT'S SELF DATA");
        return;
    }
    
    
    if ([GCDAsyncUdpSocket portFromAddress:address] ==[[sessionSetupData objectForKey:@"audio"] integerValue]) {
        //NSLog(@"IT'S AUDIO DATA");
        [self recieveUdpAudioData:data];
    }
    else if ([GCDAsyncUdpSocket portFromAddress:address] ==[[sessionSetupData objectForKey:@"control"] integerValue]) {
        NSLog(@"IT'S CONTROL DATA");
        
        NSString *recievedDataString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        NSString* decryptedString = [recievedDataString decryptWithKey:KEY];
        NSData* decryptedStringData = [decryptedString dataUsingEncoding:NSUTF8StringEncoding];
        NSMutableDictionary* receivedData = (NSMutableDictionary*)[NSJSONSerialization JSONObjectWithData:decryptedStringData options:0 error:nil];
        
        [self messageReceived:receivedData];
    }
}


-(NSDictionary *) helloMessage {
    NSString *myHost = [self localWiFiIPAddress];
    NSString *speakerHost = [sessionSetupData objectForKey:@"speakerHost"];
    
    NSMutableDictionary *newMessageObject = [[NSMutableDictionary alloc] init];
    [newMessageObject setObject:@"hello" forKey:@"id"];
    
    if ([_mode isEqualToString:@"LISTEN"]) {
        [newMessageObject setObject:@"0" forKey:@"type"];}
    
    if ([_mode isEqualToString:@"TRANSLATE"]) {
        [newMessageObject setObject:@"1" forKey:@"type"];}
    
    if (myHost) {
        [newMessageObject setObject:myHost forKey:@"my_host"];}
    if (speakerHost) {
        [newMessageObject setObject:speakerHost forKey:@"mySpeakerHost"];}
    
    return (NSDictionary *) newMessageObject;

}




@end
