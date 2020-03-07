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
#import "CustomAlertView.h"
#import "LocalizationSystem.h"

#define waitInterval 60
#define sessionInterval 300

@class GCDAsyncSocket;
@class GCDAsyncUdpSocket;
@protocol ConnectionDelegate;

@interface Connect : NSObject <NSNetServiceDelegate,NSNetServiceBrowserDelegate>
{
    
    GCDAsyncUdpSocket *udpSocket_server_audio;
    GCDAsyncUdpSocket *udpSocket_server_control;
    GCDAsyncUdpSocket *udpSocket_client_audio;
    GCDAsyncUdpSocket *udpSocket_client_control;
    
    id<ConnectionDelegate> connectionDelegate;

    // for server
    NSNetService *netService;
    NSMutableSet *connectedSockets;
    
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

    UInt16 sendedPackets;
    int recievedPackets;
    
    NSTimer *reconnectTimer;
    BOOL restoreConnection;
    
    BOOL personalHotspotMode;
    BOOL wifiStatus;
    BOOL onAir;
    BOOL subStream;
    
}

@property(nonatomic,retain) id<ConnectionDelegate> connectionDelegate;
@property(nonatomic,readonly) NSMutableArray *serverList;
@property(nonatomic,readonly) NSMutableSet *connectedSockets;

@property (nonatomic, strong) NSString *_mode;
@property (nonatomic, assign) NSInteger selectedStream;
@property (nonatomic, strong) NSString *streamName;
@property (nonatomic) BOOL connectStatus;
@property(nonatomic,readonly) NSMutableDictionary *receivedMessage;
@property(nonatomic,strong) NSMutableDictionary *sessionSetupData;
@property(nonatomic,readonly) NSDictionary *receivedVotingData;
@property (nonatomic) UInt16 sendedPackets;
@property (nonatomic) int recievedPackets;
@property (nonatomic) BOOL restoreConnection;
@property (nonatomic) NSTimer *reconnectTimer;
@property (nonatomic) BOOL personalHotspotMode;
@property (nonatomic) BOOL onAir;
@property (nonatomic) UInt16 tcpPort;
@property (nonatomic) BOOL activeSession;
@property (nonatomic, strong) NSString *localIP;

@property (nonatomic, strong) NSString *key;

- (void) startServer;
- (void) stopServer;
- (void) startBrowser;
- (void) refreshBrowser;
- (void) connect;
- (void) disconnect;

- (void) closeByUser;

- (void) messageReceived:(NSMutableDictionary *) newMessage;
- (void) sendMessage:(NSDictionary *) newMessage;
- (void) sendTextMessage:(NSDictionary *) newMessage;

- (void) sendVotingData:(NSDictionary *) votingData;
- (void) sendVotingAnswer:(NSDictionary *) newAnswer;

- (void) sendUdpAudioData:(NSData *) audioData;
- (void) recieveUdpAudioData:(NSData *) audioData;


- (NSString *) localWiFiIPAddress;

//- (void) sendUdpControlData;


@property (nonatomic) Reachability *wifiReachability;
- (void)updateInterfaceWithReachability:(Reachability *)reach;
- (void) monitorOnAirStatus;
- (NSString *)currentWifiName;


@end

@protocol ConnectionDelegate <NSObject>
@optional
- (void) numberOfListeners;
- (void) updateServerList;
- (void) connectionStatus;
- (void) updateMessagesList:(NSDictionary *) info;
- (void) setupSession;
- (void) recieveUdpAudioData:(NSData *) audioData;

- (void) recieveVotingData;
- (void) recieveVotingResult;
- (void) recieveVotingAnswer;

-(void) updateWiFiStatus:(BOOL) connected withName:(NSString*) name;

@end







