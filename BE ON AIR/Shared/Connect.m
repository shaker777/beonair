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
//#define UDP_SOCKET_PORT 54321


#warning Check for the correct KEY
/*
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
*/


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


@implementation Connect
@synthesize _mode, selectedStream, connectionDelegate, serverList, connectedSockets, connectStatus, receivedMessage, streamName, sessionSetupData, countPackets, restoreConnection, reconnectTimer, personalHotspotMode, receivedVotingData, onAir;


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
    return address;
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

#pragma mark Print setup info
-(void) printSetupInfo
{
    /*
    NSLog (@"Session setup:");
    NSLog (@"Stream name: %@",[sessionSetupData objectForKey:@"streamName"]);
    NSLog (@"LocalRecording: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[sessionSetupData objectForKey:@"localRecording"] boolValue]]]);
    NSLog (@"AllowRecording: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[sessionSetupData objectForKey:@"allowRecording"] boolValue]]]);
    NSLog (@"AccessByPasscode: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[sessionSetupData objectForKey:@"accessByPasscode"] boolValue]]]);
    NSLog (@"Passcode: %@",[sessionSetupData objectForKey:@"passcode"]);
    NSLog (@"Multicast: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[sessionSetupData objectForKey:@"multicast"] boolValue]]]);
    NSLog (@"UDP port: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithInt:[[sessionSetupData objectForKey:@"udpPort"] integerValue]]]);
    
    NSLog (@"Substream: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[sessionSetupData objectForKey:@"subStream"] boolValue]]]);
    NSLog (@"Speaker host: %@",[sessionSetupData objectForKey:@"speakerHost"]);
    NSLog (@"Speaker port: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithInt:[[sessionSetupData objectForKey:@"speakerPort"] integerValue]]]);
    
    */
    
    NSLog (@"printSetupInfo UDP port: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithInt:[[sessionSetupData objectForKey:@"udpPort"] integerValue]]]);
}


#pragma mark -
#pragma mark SERVER methods

- (void) startServer
{
    //reachability = [Reachability reachabilityForLocalWiFi];
    //[reachability startNotifier];
    
    
    [self monitorOnAirStatus];
    
    tcpSocket_server = [[GCDAsyncSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
    tcpSocket_server.delegate = self;
    if (connectedSockets == nil) {
        connectedSockets = [[NSMutableArray alloc] init];
    }

    NSError *err = nil;
    
    NSString *strName = [[NSUserDefaults standardUserDefaults] objectForKey:@"lastStreamName"];
    if ([streamName isEqualToString:strName]) {
        self.tcpPort = [[[NSUserDefaults standardUserDefaults] objectForKey:@"tcpPort"] integerValue];
    }
    
    
    NSLog(@"AcceptOnPort: -> %hu", self.tcpPort);
    if (![tcpSocket_server acceptOnPort:self.tcpPort error:&err])
    {
        [tcpSocket_server acceptOnPort:0 error:&err];
        
        ////NSLog(@"Error in acceptOnPort:error: -> %@", err);
        /*
        CustomAlertView* alert = [[CustomAlertView alloc] initWithTitle:SMLocalizedString(@"Connection error", nil)
                                                        message:SMLocalizedString(@"Please try again",nil)
                                                        delegate:nil
                                                        cancelButtonTitle:@"Ok"
                                                        otherButtonTitles:nil];
        [alert show];
        */
    }
    
    self.tcpPort = [tcpSocket_server localPort];
    NSLog(@"Final port: -> %hu", self.tcpPort);
    
    if (self.tcpPort !=0) {
        [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithInteger:self.tcpPort ]forKey:@"tcpPort"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    
    //[self.connectionDelegate updatePortInfo:self.tcpPort];
    
    [tcpSocket_server performBlock:^{
        [tcpSocket_server enableBackgroundingOnSocket];
    }];
    
    [tcpSocket_server setAutoDisconnectOnClosedReadStream:NO];
    
    netService = [[NSNetService alloc] initWithDomain:@""
                                                 type:@"_beonair._tcp."
                                                 name:streamName
                                                 port:self.tcpPort];
    [netService scheduleInRunLoop:[NSRunLoop currentRunLoop] forMode:NSRunLoopCommonModes];
	[netService publish];
	[netService setDelegate:self];

    NSLog(@"Server started on host %@ port: %hu", [self localWiFiIPAddress],[tcpSocket_server localPort]);
    
    //==========  OPEN UDP SOCKET ============
    
    udpSocket_server = [[GCDAsyncUdpSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
    [udpSocket_server bindToPort:0 error:&err];
    if (!personalHotspotMode) {
        [udpSocket_server enableBroadcast:YES error:&err];
    }
    /*
    [udpSocket_server performBlock:^{
        [udpSocket_server enableBackgroundingOnSockets];
    }];
    */
    [self registerForAudioObjectNotifications];
    
    
    //NSString *className = NSStringFromClass([sessionSetupData class]);
    //NSLog(@"CLASS IN START SERVER: %@", className);
    
    [sessionSetupData setObject:[NSNumber numberWithInt:[udpSocket_server localPort]] forKey:@"udpPort"];
    
    if ([_mode isEqualToString:@"TRANSLATE"]) {
        [sessionSetupData setObject:[NSNumber numberWithBool:YES] forKey:@"subStream"];
    }
    if ([_mode isEqualToString:@"SPEAK"]) {
        NSString *speakerHost = [self localWiFiIPAddress];
        int speakerPort = [tcpSocket_server localPort];
        if (speakerHost != nil) {
            [sessionSetupData setObject:speakerHost forKey:@"speakerHost"];
        }
        else {
            [sessionSetupData setObject:@"172.20.10.1" forKey:@"speakerHost"];
        }
        [sessionSetupData setObject:[NSNumber numberWithInt:speakerPort] forKey:@"speakerPort"];
    }
    
    
    
    [self printSetupInfo];

}

- (void) stopServer
{
    [udpSocket_server closeAfterSending];
    [serverService stop];
    [tcpSocket_server disconnect];
    
    NSUInteger i;
    for (i = 0; i < [connectedSockets count]; i++)
    {
        [[connectedSockets objectAtIndex:i] disconnect];
    }
    [connectedSockets removeAllObjects];
    connectedSockets = nil;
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
    /*
    [[NSNotificationCenter defaultCenter] addObserver: self
                                             selector: @selector (stopServer)
                                                 name: @"BeginInterruptionNotification"
                                               object: nil];
     */
    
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

// for server
- (void) sendUdpData:(NSData *) audioData
{
    // UNICAST MODE
    if (personalHotspotMode) {
        if ([connectedSockets count]>0) {
            NSUInteger i;
            for (i = 0; i < [connectedSockets count]; i++)
            {
                NSString *host = [[connectedSockets objectAtIndex:i] connectedHost];
                [udpSocket_server sendData:audioData toHost:host port:[udpSocket_server localPort] withTimeout:-1 tag:1];
                ////NSLog(@"Packet %i sended to host:%@", countPackets, host);
            }
        }
    }
    else {
        // MULTICAST MODE
        [udpSocket_server sendData:audioData toHost:kBroadcastHost port:[udpSocket_server localPort] withTimeout:-1 tag:1];
    }
    /*
    UInt64 dataSize;
    dataSize = [audioData length];
    printf("Packet sended! Packet:%i, size: %llu\n", countPackets, dataSize);
    countPackets= countPackets+1;
    */
}

#pragma mark Net Service delegate for server

// for server
- (void)netServiceDidPublish:(NSNetService *)ns
{
	//NSLog(@"Service published: domain(%@) type(%@) name(%@) port(%i)", [ns domain], [ns type], [ns name], (int)[ns port]);
    
   // [self printSetupInfo];
}

- (void)netServiceDidStop:(NSNetService *)ns
{
    //NSLog(@"Service stoped: domain(%@) type(%@) name(%@) port(%i)", [ns domain], [ns type], [ns name], (int)[ns port]);

}


// for server
- (void)netService:(NSNetService *)ns didNotPublish:(NSDictionary *)errorDict
{
    //NSString *errorCode = [errorDict objectForKey:@"NSNetServicesErrorCode"];
    //NSLog(@"Service %@ did not publish! Error code: %@", [ns name], errorCode);
}

#pragma mark Socket delegate for server

// for server
- (void)socketDidDisconnect:(GCDAsyncSocket *)sock withError:(NSError *)err
{
    
    NSLog(@"Diconnect from server: %@ with error: %@", sock, err.localizedDescription);
    /*
    if (sock == tcpSocket_client_second) {
        NSLog(@"Listener diconnect from speaker only");
        return;
    }
    */
    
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
    //NSString *jsonString = [dictionaryToSend JSONString];
    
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
    
    //NSLog(@"Ecrypted data: %@",encryptedString);
    //NSLog(@"Sended data: %@",stringToSend);
    //NSLog(@"Lenght:%i",stringToSend.length);
    }
}

#pragma mark UDP Socket delegate for server

 - (void)udpSocket:(GCDAsyncUdpSocket *)sock didSendDataWithTag:(long)tag
 {
     //NSLog(@"Data with tag:%ld sended!", tag);
     //printf("Packet sended! Packet:%i\n", countPackets);
     //countPackets= countPackets+1;
 }
 


#pragma mark -
#pragma mark CLIENT methods

- (void) startBrowser;
{
    /*
    if (!reachability) {
        reachability = [Reachability reachabilityForLocalWiFi];
        [reachability startNotifier];
    }
     */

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
    NSLog(@"connect...");
    //NSLog(@"+++++++++what in sessionSetupData: %@",sessionSetupData);
    
    
    //NSLog(@"serverList count: %i", serverList.count);
    //NSLog(@"currentServerService in  connect method: %@", [currentServerService name]);
    
    if ([serverList count]>0) {
        
        if (restoreConnection == NO) {
            serverService = [serverList objectAtIndex:selectedStream];
            currentServerService = serverService;
            //NSLog(@"connect to currentServerService: %@", [currentServerService name]);
            [currentServerService setDelegate:self];
            [currentServerService resolveWithTimeout:5.0];
            //[self openUDP];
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
                //else
                    //return;
            }
             
            //[currentServerService setDelegate:self];
            //[currentServerService resolveWithTimeout:5.0];
            
        }
        
        //NSLog(@"Selected server: %@",[serverService name]);
       
    }
    
    
    
    countPackets = 0;
}

-(void) openUDP
{
    NSLog(@"+++++ openUDP");
    
    //==========  OPEN UDP SOCKET ============
    udpSocket_client = [[GCDAsyncUdpSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
    NSError *error = nil;
    
    uint16_t udpPort = [[sessionSetupData objectForKey:@"udpPort"] integerValue];
    if (![udpSocket_client bindToPort:udpPort error:&error])
        {
            NSLog(@"Error binding to port: %@", error);
            return;
        }

    // MULTICAST MODE
    if (!personalHotspotMode) {
        if(![udpSocket_client joinMulticastGroup:kBroadcastHost error:&error]){
            NSLog(@"Error connecting to multicast group: %@", error);
            return;
        }
    }
      
    if (![udpSocket_client beginReceiving:&error])
        {
            //NSLog(@"Error receiving: %@", error);
            return;
        }
    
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
        [udpSocket_client close];
        [tcpSocket_client disconnect];
        [tcpSocket_client_second disconnect];
        tcpSocket_client_second = nil;
        tcpSocket_client = nil;
        udpSocket_client = nil;
        connectedSockets = nil;
        
        //serverAddresses = nil;
        //netServiceBrowser = nil;
        
        if ([_mode isEqualToString:@"TRANSLATE"]) {
            [serverService stop];
            serverService = nil;
            netService = nil;
            [currentServerService stop];
            //currentServerService = nil;
            [udpSocket_server close];
            udpSocket_server = nil;
        }
        
    }
}

- (void) closeByUser
{
    sessionSetupData = nil;
    self.activeSession = NO;
    NSLog(@"Closed by user");
    currentServerService = nil;
    [serverService stop];
    serverService = nil;
    netService = nil;
}

- (void) reconnect
{
    NSLog(@"reconnect...");
    restoreConnection = YES;
    reconnectTimer = [NSTimer scheduledTimerWithTimeInterval:2 target:self selector:@selector(connect)userInfo:nil repeats:YES];
}

#pragma mark For messages

- (void) sendMessage:(NSDictionary *) newMessage
{
    //сообщение
    NSMutableDictionary *dictionaryToSend = [NSMutableDictionary dictionaryWithDictionary:newMessage];
    // разделитель пакетов
    NSString *terminatorString = @"\r\n";
    // json из сообщения
    //NSString *jsonString = [dictionaryToSend JSONString];
//#warning HERE JSON LOGIC
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dictionaryToSend
                                                       options:NSJSONWritingPrettyPrinted // Pass 0 if you don't care about the readability of the generated string
                                                         error:&error];
    
    if (! jsonData) {
        NSLog(@"Got an error: %@", error);
    } else {
        NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        
 
    
    // шифрование json
    NSString* encryptedString = [jsonString encryptWithKey:KEY];
    // к зашифрованному сообщению добавляется разделитель пакетов
    NSString* stringToSend = [NSString stringWithFormat:@"%@%@",encryptedString, terminatorString];
    
    NSLog(@"Message sended:%@",stringToSend);
    //NSLog(@"Lenght:%i",stringToSend.length);
    
    // строка конвертируется в дату
    NSData* messageData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];
    
    // дата отправляется в сеть
    //if ([[sessionSetupData objectForKey:@"subStream"] boolValue] == YES) {
        if (tcpSocket_client_second != nil){
        [tcpSocket_client_second writeData:messageData withTimeout:-1 tag:0];
    }
    else {
        [tcpSocket_client writeData:messageData withTimeout:-1 tag:0];
    }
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
        //if (![_mode isEqualToString:@"TRANSLATE"]) {
            receivedVotingData = newMessage;
            [connectionDelegate recieveVotingResult];
        //}
    }
    else if ([idString isEqualToString:@"setup"]) {
        
        
        BOOL alreadyRecieved = NO;
        if (sessionSetupData && [[sessionSetupData objectForKey:@"subStream"] boolValue] != [[newMessage objectForKey:@"subStream"] boolValue] && [_mode isEqualToString:@"LISTEN"]) {
            NSLog(@"Seesion already recieved, skip this");
            alreadyRecieved = YES;
            subStream= [[sessionSetupData objectForKey:@"subStream"] boolValue];
        }
        else {
            NSLog(@"messageReceived - RECIEVED SETUP: %@", newMessage);
            sessionSetupData = [NSMutableDictionary dictionaryWithDictionary:newMessage];
            subStream= [[newMessage objectForKey:@"subStream"] boolValue];
        }
        
        
        if (subStream == NO) {
            
            // Process session setup
            if (restoreConnection == NO ){
                [connectionDelegate setupSession];
            }
            if (subStream == YES && alreadyRecieved == NO) {
                [self openSecondtcpPort];
            }
        }
        else {
            //if (restoreConnection == NO && [_mode isEqualToString:@"LISTEN"]) {
            if ([_mode isEqualToString:@"LISTEN"] && alreadyRecieved == NO) {
                [self openSecondtcpPort];}
        }
        
        if (alreadyRecieved == NO) {
            [self openUDP];}
    }
    
    
    
}

-(void) openSecondtcpPort
{
    NSLog(@"Open second tcp port");
    
    if (tcpSocket_client_second == nil)
	{
        tcpSocket_client_second = [[GCDAsyncSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
        tcpSocket_client_second.delegate = self;
		BOOL done = NO;
        
        CustomAlertView* alert = [[CustomAlertView alloc] initWithTitle:SMLocalizedString(@"No connection",nil)
                                                                message:SMLocalizedString(@"Unable connect to the stream", nil)
                                                               delegate:nil
                                                      cancelButtonTitle:@"Ok"
                                                      otherButtonTitles:nil];
        
        NSError *err = nil;
        if ([tcpSocket_client_second connectToHost:[sessionSetupData objectForKey:@"speakerHost"] onPort:[[sessionSetupData objectForKey:@"speakerPort"] integerValue] error:&err])
        {
            done = YES;
            //NSLog(@"Connected!");
            [tcpSocket_client_second readDataToData:[GCDAsyncSocket CRLFData] withTimeout:-1.0 tag:0];
            if (restoreConnection == NO ){
                [connectionDelegate setupSession];
            }
            
        }
        else
        {
            [alert show];
        }
        if (!done)
        {
            [alert show];
        }
	}
}

#pragma mark For voting

- (void)sendVotingData:(NSDictionary *) newVotingData
{
    ////NSLog(@"sended");
    NSDictionary *dictionaryToSend = newVotingData;
    NSString *terminatorString = @"\r\n";
    //NSString *jsonString = [dictionaryToSend JSONString];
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
    ////NSLog(@"Voting data sended: %@",stringToSend);
    NSData* votingData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];
    ////NSLog(@"Voting data JSON string: %@", stringToSend);
    for (int i = 0; i < [connectedSockets count]; i++)
    {
        [[connectedSockets objectAtIndex:i] writeData:votingData withTimeout:-1 tag:0];
        
        //NSString *host = [[connectedSockets objectAtIndex:i] connectedHost];
        ////NSLog(@"Sended voting data to client: %@", host);
    }
    }
}

- (void) sendVotingAnswer:(NSDictionary *) newAnswer
{
    NSDictionary *dictionaryToSend = newAnswer;
    NSString *terminatorString = @"\r\n";
    //NSString *jsonString = [dictionaryToSend JSONString];
    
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
   // //NSLog(@"Answer sended: %@",stringToSend);
    NSData* answerData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];
    ////NSLog(@"Voting answer JSON string: %@", stringToSend);
    if ([_mode isEqualToString:@"LISTEN"] && [[sessionSetupData objectForKey:@"subStream"] boolValue] == YES) {
        [tcpSocket_client_second writeData:answerData withTimeout:-1 tag:0];
    }
    else {
        [tcpSocket_client writeData:answerData withTimeout:-1 tag:0];
    }
    }
}

#pragma mark Recieve data via UDP

// for client
- (void) recieveUdpData:(NSData *) audioData
{
    /*
    UInt64 dataSize;
    dataSize = [audioData length];
    printf("Packet recieved! Packet:%i, size: %llu\n", countPackets, dataSize);
    countPackets= countPackets+1;
    */
    
    if ([_mode isEqualToString:@"SPEAK"]) {
       // //NSLog(@"Audio recieved!");
    }
    else {
        [connectionDelegate recieveUdpData:audioData];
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
    
    /*
    if ([[net_Service name] isEqualToString:[netService name]])
    {
        if ([_mode isEqualToString:@"SPEAK"]) {
            ////NSLog(@"Network service monitoring checked!");
        }
        else {
             ////NSLog(@"Self service!");
        }
    }
    else{
        [serverList addObject:net_Service];
        [connectionDelegate updateServerList];
        //NSLog(@"Did Find Service: %@", [net_Service name]);
    }
     */
    
}

// for client
- (void)netServiceBrowser:(NSNetServiceBrowser *)sender
         didRemoveService:(NSNetService *)net_Service
               moreComing:(BOOL)moreServicesComing
{
	//NSLog(@"Did Remove Service: %@", [net_Service name]);
    
    NSLog(@"KILLED SERVICE: %@\nCURRENT SERVICE: %@", [net_Service name], [currentServerService name]);
    
    if (connected && [[net_Service name] isEqualToString:[currentServerService name]]) {
        connectStatus = NO;
        [connectionDelegate connectionStatus];
        //[tcpSocket_client disconnect];
        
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
    
	if (tcpSocket_client == nil)
	{
        tcpSocket_client = [[GCDAsyncSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
        tcpSocket_client.delegate = self;
		
		[self connectToAddress];
	}
}

// for client
- (void)netService:(NSNetService *)sender didNotResolve:(NSDictionary *)errorDict
{
    NSLog(@"Unable connect to the stream. Error: %@. Resolve again", [errorDict objectForKey:NSNetServicesErrorCode]);
    //[self disconnect];
    [self connect];
}


/*
// Sent when the service stops
- (void)netServiceDidStop:(NSNetService *)ns
{
     //NSLog(@"Service %@ did stop!", [ns name]);
}
*/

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
    
    /*
    CustomAlertView* alert = [[CustomAlertView alloc] initWithTitle:SMLocalizedString(@"No connection",nil)
                                                        message:SMLocalizedString(@"Unable connect to the stream", nil)
                                                        delegate:nil
                                                        cancelButtonTitle:@"Ok"
                                                        otherButtonTitles:nil];
    */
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
    else
    {
        //[alert show];
    }
	if (!done)
	{
        //[alert show];
	}
    addr = nil;
}

#pragma mark Socket delegate for client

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
    
    //[sock readDataToData:[GCDAsyncSocket CRLFData] withTimeout:-1.0 tag:0];
    
}

// for client and server
- (void)socket:(GCDAsyncSocket *)sock didReadData:(NSData *)data withTag:(long)tag
{
    // Правильный код
    NSString *recievedDataString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    
    NSString* decryptedString = [recievedDataString decryptWithKey:KEY];

//#warning HERE JSON LOGIC
    NSData* decryptedStringData = [decryptedString dataUsingEncoding:NSUTF8StringEncoding];
    NSMutableDictionary* receivedData = (NSMutableDictionary*)[NSJSONSerialization JSONObjectWithData:decryptedStringData options:0 error:nil];
    
    //NSLog(@"didReadData - RECIEVED SETUP: %@", receivedData);
    
    [self messageReceived:receivedData];
    
    [sock readDataToData:[GCDAsyncSocket CRLFData] withTimeout:-1.0 tag:0];
    
    //NSLog(@"Recieved data:%@",recievedDataString);
    //NSLog(@"Lenght:%i",recievedDataString.length);
    //NSLog(@"Decrypted:%@",decryptedString);

    
}


#pragma mark UDP Socket delegate for client

// for client
- (void)udpSocket:(GCDAsyncUdpSocket *)sock didReceiveData:(NSData *)data fromAddress:(NSData *)address
withFilterContext:(id)filterContext
{
    
    countPackets= countPackets+1;
    
    [self recieveUdpData:data];
}




@end
