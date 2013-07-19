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
#define UDP_SOCKET_PORT 54321


@implementation Connect
@synthesize _mode, selectedStream, connectionDelegate, serverList, connectedSockets, connectStatus, receivedMessage, streamName, sessionSetupData, countPackets, restoreConnection, reconnectTimer, personalHotspotMode, receivedVotingData, onAir;

#pragma mark Check IP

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
    wifiStatus = YES;
    BOOL isConnectedProperly = ([[Reachability reachabilityForInternetConnection] currentReachabilityStatus] == ReachableViaWiFi);
    if (!isConnectedProperly) {
        wifiStatus = NO;
    }
    
}

#pragma mark Print setup info
-(void) printSetupInfo
{
    NSLog (@"Session setup:");
    NSLog (@"Stream name: %@",[sessionSetupData objectForKey:@"streamName"]);
    NSLog (@"LocalRecording: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[sessionSetupData objectForKey:@"localRecording"] boolValue]]]);
    NSLog (@"AllowRecording: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[sessionSetupData objectForKey:@"allowRecording"] boolValue]]]);
    NSLog (@"AllowMessages: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[sessionSetupData objectForKey:@"allowMessages"] boolValue]]]);
    NSLog (@"AllowVoting: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[sessionSetupData objectForKey:@"allowVoting"] boolValue]]]);
    NSLog (@"AccessByPasscode: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[sessionSetupData objectForKey:@"accessByPasscode"] boolValue]]]);
    NSLog (@"Passcode: %@",[sessionSetupData objectForKey:@"passcode"]);
    NSLog (@"Multicast: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[sessionSetupData objectForKey:@"multicast"] boolValue]]]);
    NSLog (@"UDP port: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithInt:[[sessionSetupData objectForKey:@"udpPort"] integerValue]]]);
    
    NSLog (@"Substream: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[sessionSetupData objectForKey:@"subStream"] boolValue]]]);
    NSLog (@"Speaker host: %@",[sessionSetupData objectForKey:@"speakerHost"]);
    NSLog (@"Speaker port: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithInt:[[sessionSetupData objectForKey:@"speakerPort"] integerValue]]]);
}


#pragma mark -
#pragma mark SERVER methods

- (void) startServer
{
    [self monitorOnAirStatus];
    
    tcpSocket_server = [[GCDAsyncSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
    if (connectedSockets == nil) {
        connectedSockets = [[NSMutableArray alloc] init];
    }

    NSError *err = nil;
    
    if (![tcpSocket_server acceptOnPort:tcpPort error:&err])
    {
        //NSLog(@"Error in acceptOnPort:error: -> %@", err);
        CustomAlertView* alert = [[CustomAlertView alloc] initWithTitle:NSLocalizedString(@"Connection error", nil)
                                                        message:NSLocalizedString(@"Please try again",nil)
                                                        delegate:nil
                                                        cancelButtonTitle:@"Ok"
                                                        otherButtonTitles:nil];
        [alert show];
    }
    
    tcpPort = [tcpSocket_server localPort];
    
    [tcpSocket_server performBlock:^{
        [tcpSocket_server enableBackgroundingOnSocket];
    }];
    
    [tcpSocket_server setAutoDisconnectOnClosedReadStream:NO];
    
    netService = [[NSNetService alloc] initWithDomain:@""
                                                 type:@"_speakermate._tcp."
                                                 name:streamName
                                                 port:tcpPort];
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
    [udpSocket_server performBlock:^{
        [udpSocket_server enableBackgroundingOnSockets];
    }];
    
    [self registerForAudioObjectNotifications];
    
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
		NSLog(@"NetService: stop");
		[netService stop];
		[netService removeFromRunLoop:[NSRunLoop currentRunLoop] forMode:NSRunLoopCommonModes];
		netService = nil;
	}
}

- (void) registerForAudioObjectNotifications {
    [[NSNotificationCenter defaultCenter] addObserver: self
                                             selector: @selector (stopServer)
                                                 name: @"BeginInterruptionNotification"
                                               object: nil];
    
    [[NSNotificationCenter defaultCenter] addObserver: self
                                             selector: @selector (startServer)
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
        NSLog(@"OnAir");
    }
    else {
        onAir = NO;
        NSLog(@"Offline");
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
                //NSLog(@"Packet %i sended to host:%@", countPackets, host);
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
	NSLog(@"Service published: domain(%@) type(%@) name(%@) port(%i)", [ns domain], [ns type], [ns name], (int)[ns port]);
    
   // [self printSetupInfo];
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

// for server
- (void)socketDidDisconnect:(GCDAsyncSocket *)sock withError:(NSError *)err
{
    if ([_mode isEqualToString:@"LISTEN"]) {
       // NSLog(@"Diconnect from server with error:%@", err);
    }
    
    if ([_mode isEqualToString:@"SPEAK"]) {
        if (sock != tcpSocket_server)
        {
            [connectedSockets removeObject:sock];
            [connectionDelegate numberOfListeners];
            //NSLog(@"Client diconnected with error:%@", err);
        }
    }
}

// for server
- (void)socket:(GCDAsyncSocket *)sock didAcceptNewSocket:(GCDAsyncSocket *)newSocket
{
    if ([_mode isEqualToString:@"SPEAK"]) {
    @synchronized(connectedSockets)
	{
		[connectedSockets addObject:newSocket];
       // NSLog(@"Connected sockets:%i", [connectedSockets count]);
        [connectionDelegate numberOfListeners];
	}
    }
	
	NSString *host = [newSocket connectedHost];
	UInt16 port = [newSocket connectedPort];
    NSLog(@"Accepted client %@:%hu", host, port);
    
    
    // Send session setup to client

    NSMutableDictionary *dictionaryToSend = sessionSetupData;
    NSString *terminatorString = @"\r\n";
    NSString* stringToSend = [NSString stringWithFormat:@"%@%@",[dictionaryToSend JSONString], terminatorString];
    //NSLog(@"Setup sended: %@",stringToSend);
    NSData* messageData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];
    
    [newSocket writeData:messageData withTimeout:-1 tag:0];
    [newSocket readDataToData:[GCDAsyncSocket CRLFData] withTimeout:-1.0 tag:0];
}

#pragma mark UDP Socket delegate for server

 - (void)udpSocket:(GCDAsyncUdpSocket *)sock didSendDataWithTag:(long)tag
 {
    // NSLog(@"Data with tag:%ld sended!", tag);
     //printf("Packet sended! Packet:%i\n", countPackets);
     //countPackets= countPackets+1;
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
    [netServiceBrowser searchForServicesOfType:@"_speakermate._tcp." inDomain:@""];
    restoreConnection = NO;
}

- (void) connect
{
    if ([serverList count]>0) {
        
        if (restoreConnection == NO) {
            serverService = [serverList objectAtIndex:selectedStream];
            currentServerService = serverService;
            
            [currentServerService setDelegate:self];
            [currentServerService resolveWithTimeout:5.0];
            //[self openUDP];
        }
        else {
            for (int i=0; i<[serverList count]; i++) {
                serverService = [serverList objectAtIndex:i];
                if ([[serverService name] isEqualToString:[currentServerService name]])
                    {
                        currentServerService = serverService;
                    }
                else
                    return;
            }
             
            [currentServerService setDelegate:self];
            [currentServerService resolveWithTimeout:5.0];
            //[self openUDP];
            
        }
        
        //NSLog(@"Selected server: %@",[serverService name]);
       
    }
    
    
    
    countPackets = 0;
}

-(void) openUDP
{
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
            NSLog(@"Error receiving: %@", error);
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
        
        [connectionDelegate updateServerList];
        [serverService stop];
        serverService = nil;
        [udpSocket_client close];
        [tcpSocket_client disconnect];
        tcpSocket_client = nil;
        udpSocket_client = nil;
        connectedSockets = nil;
        netService = nil;
        //currentServerService = nil;
        //serverAddresses = nil;
        //netServiceBrowser = nil;
    }
}

- (void) reconnect
{
    restoreConnection = YES;
    reconnectTimer = [NSTimer scheduledTimerWithTimeInterval:2 target:self selector:@selector(connect)userInfo:nil repeats:YES];
}

#pragma mark For messages

- (void) sendMessage:(NSDictionary *) newMessage
{
    NSDictionary *dictionaryToSend = newMessage;
    NSString *terminatorString = @"\r\n";
    NSString* stringToSend = [NSString stringWithFormat:@"%@%@",[dictionaryToSend JSONString], terminatorString];
    //NSLog(@"Message sended: %@",stringToSend);
    NSData* messageData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];

    
    if ([[sessionSetupData objectForKey:@"subStream"] boolValue] == YES) {
        [tcpSocket_client_second writeData:messageData withTimeout:-1 tag:0];
    }
    else {
        [tcpSocket_client writeData:messageData withTimeout:-1 tag:0];
    }
}

#pragma mark For incoming data

// for client and server
- (void) messageReceived:(NSMutableDictionary *) newMessage
{
    NSString *idString = [newMessage objectForKey:@"id"];
    NSLog(@"ID: %@", idString);
    
    if ([idString isEqualToString:@"message"]) {
        // Process message
        receivedMessage = newMessage;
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
        if (![_mode isEqualToString:@"TRANSLATE"]) {
            receivedVotingData = newMessage;
            [connectionDelegate recieveVotingResult];
        }
    }
    else if ([idString isEqualToString:@"setup"]) {
        if (subStream == NO) {
            subStream= [[newMessage objectForKey:@"subStream"] boolValue];
            // Process session setup
            sessionSetupData = newMessage;
            if (restoreConnection == NO ){
                [connectionDelegate setupSession];
            }
            [self openUDP];
            [self printSetupInfo];
            if (subStream == YES) {
                [self openSecondTCPport];
            }
        }
    }
}

-(void) openSecondTCPport
{
    NSLog(@"Open second tcp port");
    
    if (tcpSocket_client_second == nil)
	{
        tcpSocket_client_second = [[GCDAsyncSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
		BOOL done = NO;
        
        CustomAlertView* alert = [[CustomAlertView alloc] initWithTitle:NSLocalizedString(@"No connection",nil)
                                                                message:NSLocalizedString(@"Unable connect to stream", nil)
                                                               delegate:nil
                                                      cancelButtonTitle:@"Ok"
                                                      otherButtonTitles:nil];
        
        NSError *err = nil;
        if ([tcpSocket_client_second connectToHost:[sessionSetupData objectForKey:@"speakerHost"] onPort:[[sessionSetupData objectForKey:@"speakerPort"] integerValue] error:&err])
        {
            done = YES;
            NSLog(@"Connected!");
            [tcpSocket_client_second readDataToData:[GCDAsyncSocket CRLFData] withTimeout:-1.0 tag:0];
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
    NSLog(@"sended");
    NSDictionary *dictionaryToSend = newVotingData;
    NSString *terminatorString = @"\r\n";
    NSString* stringToSend = [NSString stringWithFormat:@"%@%@",[dictionaryToSend JSONString], terminatorString];
    //NSLog(@"Voting data sended: %@",stringToSend);
    NSData* votingData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];

    for (int i = 0; i < [connectedSockets count]; i++)
    {
        [[connectedSockets objectAtIndex:i] writeData:votingData withTimeout:-1 tag:0];
        
        //NSString *host = [[connectedSockets objectAtIndex:i] connectedHost];
        //NSLog(@"Sended voting data to client: %@", host);
    }
}

- (void) sendVotingAnswer:(NSDictionary *) newAnswer
{
    NSDictionary *dictionaryToSend = newAnswer;
    NSString *terminatorString = @"\r\n";
    NSString* stringToSend = [NSString stringWithFormat:@"%@%@",[dictionaryToSend JSONString], terminatorString];
   // NSLog(@"Answer sended: %@",stringToSend);
    NSData* answerData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];
        
    if ([[sessionSetupData objectForKey:@"subStream"] boolValue] == YES) {
        [tcpSocket_client_second writeData:answerData withTimeout:-1 tag:0];
    }
    else {
        [tcpSocket_client writeData:answerData withTimeout:-1 tag:0];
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
       // NSLog(@"Audio recieved!");
    }
    else {
        [connectionDelegate recieveUdpData:audioData];
    }
}




#pragma mark Net Service delegate for client

// for client
- (void)netServiceBrowser:(NSNetServiceBrowser *)sender
           didFindService:(NSNetService *)net_Service
               moreComing:(BOOL)moreServicesComing
{
    if ([[net_Service name] isEqualToString:[netService name]])
    {
        if ([_mode isEqualToString:@"SPEAK"]) {
            //NSLog(@"Network service monitoring checked!");
        }
        else {
             //NSLog(@"Self service!");
        }
    }
    else{
        [serverList addObject:net_Service];
        [connectionDelegate updateServerList];
        NSLog(@"Did Find Service: %@", [net_Service name]);
    }
}

// for client
- (void)netServiceBrowser:(NSNetServiceBrowser *)sender
         didRemoveService:(NSNetService *)net_Service
               moreComing:(BOOL)moreServicesComing
{
	NSLog(@"Did Remove Service: %@", [net_Service name]);
    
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
		
		[self connectToAddress];
	}
}

// for client
- (void)netService:(NSNetService *)sender didNotResolve:(NSDictionary *)errorDict
{
    NSLog(@"Unable connect to stream. Error: %@. Resolve again", [errorDict objectForKey:NSNetServicesErrorCode]);
    [self disconnect];
    [self connect];
}


/*
// Sent when the service stops
- (void)netServiceDidStop:(NSNetService *)ns
{
     NSLog(@"Service %@ did stop!", [ns name]);
}
*/

// for client
- (void)connectToAddress
{
	BOOL done = NO;
	
    NSData *addr;
    addr = [serverAddresses objectAtIndex:0];
    NSLog(@"server Address: %@", addr);
    
    CustomAlertView* alert = [[CustomAlertView alloc] initWithTitle:NSLocalizedString(@"No connection",nil)
                                                        message:NSLocalizedString(@"Unable connect to stream", nil)
                                                        delegate:nil
                                                        cancelButtonTitle:@"Ok"
                                                        otherButtonTitles:nil];
    
    NSError *err = nil;
    if ([tcpSocket_client connectToAddress:addr error:&err])
    {
        done = YES;
        connectStatus = YES;
        [connectionDelegate connectionStatus];
        NSLog(@"Connected!");
        //restoreConnection = NO;
        [reconnectTimer invalidate];
        
        [tcpSocket_client readDataToData:[GCDAsyncSocket CRLFData] withTimeout:-1.0 tag:0];
    }
    else
    {
        [alert show];
    }
	if (!done)
	{
        [alert show];
	}
    addr = nil;
}

#pragma mark Socket delegate for client

// for client
- (void)socket:(GCDAsyncSocket *)sock didConnectToHost:(NSString *)host port:(UInt16)port
{
	NSLog(@"Socket:DidConnectToHost: %@ Port: %hu", host, port);
    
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
    NSString *recievedDataString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    NSLog(@"Data recieved: %@",recievedDataString);
    
    NSMutableDictionary* receivedData = (NSMutableDictionary*)[recievedDataString mutableObjectFromJSONString];
    [self messageReceived:receivedData];
    [sock readDataToData:[GCDAsyncSocket CRLFData] withTimeout:-1.0 tag:0];
    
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
