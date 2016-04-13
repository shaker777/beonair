//
//  Connect.h
//  Speakermate
//
//  Created by Alexander Troitsky on 13.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "GCDAsyncSocket.h"
#import "GCDAsyncUdpSocket.h"
#import "Reachability.h"
//#import "JSONKit.h"
#import "CustomAlertView.h"
#import "LocalizationSystem.h"
//#import "NSString+Crypt.h"



@class GCDAsyncSocket;
@class GCDAsyncUdpSocket;
@protocol ConnectionDelegate;

@interface Connect : NSObject <NSNetServiceDelegate,NSNetServiceBrowserDelegate>
{
    //UInt16 tcpPort;
    
    
    GCDAsyncUdpSocket *udpSocket_server;
    GCDAsyncUdpSocket *udpSocket_client;
    
    //GCDAsyncUdpSocket *udpSocket_monitoring;
    
    GCDAsyncSocket *tcpSocket_server;
    GCDAsyncSocket *tcpSocket_client;
    
    GCDAsyncSocket *tcpSocket_client_second;
    
    id<ConnectionDelegate> connectionDelegate;

    // for server
    NSNetService *netService;
    NSMutableArray *connectedSockets;
    
    // for client
    NSNetServiceBrowser *netServiceBrowser;
	NSNetService *serverService;
    NSNetService *currentServerService;
    NSMutableArray *serverList;
	NSMutableArray *serverAddresses;
	
	BOOL connected;
    BOOL connectStatus;
    
    NSString *_mode;
    NSInteger selectedStream;
    NSString *streamName;
    
    NSMutableDictionary *receivedMessage;
    NSMutableDictionary *sessionSetupData;
    
    NSDictionary *receivedVotingData;

    int countPackets;
    
    NSTimer *reconnectTimer;
    BOOL restoreConnection;
    
    BOOL personalHotspotMode;
    BOOL wifiStatus;
    
    BOOL onAir;
    
    BOOL subStream;
    
}

@property(nonatomic,retain) id<ConnectionDelegate> connectionDelegate;
//@property(nonatomic,retain) GCDAsyncSocket *tcpSocket;
@property(nonatomic,readonly) NSMutableArray *serverList;
@property(nonatomic,readonly) NSMutableArray *connectedSockets;

@property (nonatomic, strong) NSString *_mode;
@property (nonatomic, assign) NSInteger selectedStream;
@property (nonatomic, strong) NSString *streamName;
@property (nonatomic) BOOL connectStatus;
@property(nonatomic,readonly) NSMutableDictionary *receivedMessage;
@property(nonatomic,strong) NSMutableDictionary *sessionSetupData;
@property(nonatomic,readonly) NSDictionary *receivedVotingData;
@property int countPackets;
@property (nonatomic) BOOL restoreConnection;
@property (nonatomic) NSTimer *reconnectTimer;
@property (nonatomic) BOOL personalHotspotMode;
@property (nonatomic) BOOL onAir;
@property (nonatomic) UInt16 tcpPort;
@property (nonatomic) BOOL activeSession;
//@property (nonatomic, assign) NSNetServiceBrowser *netServiceBrowser;

- (void) startServer;
- (void) stopServer;
- (void) startBrowser;
- (void) refreshBrowser;
- (void) connect;
- (void) disconnect;

- (void) closeByUser;

- (void) messageReceived:(NSMutableDictionary *) newMessage;
- (void) sendMessage:(NSDictionary *) newMessage;

- (void)sendVotingData:(NSDictionary *) votingData;
- (void) sendVotingAnswer:(NSDictionary *) newAnswer;

- (void) sendUdpData:(NSData *) audioData;
- (void) recieveUdpData:(NSData *) audioData;


@property (nonatomic) Reachability *wifiReachability;
- (void)updateInterfaceWithReachability:(Reachability *)reach;
- (BOOL) activePersonalHotspot;
- (void) monitorOnAirStatus;
- (NSString *)currentWifiName;


@end

@protocol ConnectionDelegate <NSObject>
@optional
- (void) numberOfListeners;
- (void) updateServerList;
- (void) connectionStatus;
- (void) updateMessagesList;
- (void) setupSession;
- (void) recieveUdpData:(NSData *) audioData;

- (void) recieveVotingData;
- (void) recieveVotingResult;
- (void) recieveVotingAnswer;

-(void) updateWiFiStatus:(BOOL) connected withName:(NSString*) name;

//- (void) updatePortInfo:(NSUInteger) port;

@end





