//
//  LegacyAPI.h
//  Speakermate
//
//  Created by Alexander Troitsky on 13.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <BeonairCore/GCDAsyncUdpSocket.h>

#define waitInterval 60

@class GCDAsyncUdpSocket;
@protocol LegacyAPIDelegate;

@interface LegacyAPI : NSObject<GCDAsyncUdpSocketDelegate>
{
    
    GCDAsyncUdpSocket *udpSocket_server_audio;
    GCDAsyncUdpSocket *udpSocket_server_control;
    GCDAsyncUdpSocket *udpSocket_client_audio;
    GCDAsyncUdpSocket *udpSocket_client_control;
    
    id<LegacyAPIDelegate> delegate;

    // for server
    NSMutableSet *connectedSockets;
    	
	BOOL connected;
    
    NSString *_mode;
    NSString *streamName;
    
    NSMutableDictionary *sessionSetupData;
    
    NSDictionary *receivedVotingData;

    UInt16 sendedPackets;
    int recievedPackets;
        
    BOOL subStream;
    
}

@property(nonatomic,retain) id<LegacyAPIDelegate> delegate;
@property(nonatomic,readonly) NSMutableSet *connectedSockets;

@property(nonatomic,retain) GCDAsyncUdpSocket *udpSocket_server_audio;
@property(nonatomic,retain) GCDAsyncUdpSocket *udpSocket_server_control;
@property(nonatomic,retain) GCDAsyncUdpSocket *udpSocket_client_audio;
@property(nonatomic,retain) GCDAsyncUdpSocket *udpSocket_client_control;


@property (nonatomic, strong) NSString *_mode;
@property (nonatomic, assign) NSInteger selectedStream;
@property (nonatomic, strong) NSString *streamName;
@property(nonatomic,readonly) NSMutableDictionary *receivedMessage;
@property(nonatomic,strong) NSMutableDictionary *sessionSetupData;
@property(nonatomic,strong) NSMutableDictionary *sessionSetupDataToSend;
@property(nonatomic,readonly) NSDictionary *receivedVotingData;
@property (nonatomic) UInt16 sendedPackets;
@property (nonatomic) int recievedPackets;
@property (nonatomic, strong) NSString *localIP;

@property (nonatomic, strong) NSString *key;

@property (nonatomic, strong) NSMutableSet *messages;


- (void) setupSession;
- (void) connect;
- (void) closeConnections;

- (void) messageReceived:(NSMutableDictionary *) newMessage;
- (void) sendMessage:(NSDictionary *) newMessage;
- (void) sendTextMessage:(NSDictionary *) newMessage;

- (void) sendVotingData:(NSDictionary *) votingData;
- (void) sendVotingAnswer:(NSDictionary *) newAnswer;

- (void) sendUdpAudioData:(NSData *) audioData;
- (void) recieveUdpAudioData:(NSData *) audioData;


- (NSString *) localWiFiIPAddress;

// ACTUAL FUNCTIONS
- (NSDictionary*) txtRecordFromSetupData:(NSMutableDictionary *) sessionSetup;
- (NSDictionary *) decryptData:(NSString *) data;
- (NSData *) encryptData:(NSDictionary *) data;
- (NSData *) packetWithAudioData:(NSData *) audio;

@end

@protocol LegacyAPIDelegate <NSObject>
@optional
- (void) updateListenersCount:(NSInteger) count;
- (void) updateConnectionStatus:(BOOL) status error:(NSError *) err;

- (void) recieveUdpAudioData:(NSData *) audioData;

- (void) updateMessagesList:(NSDictionary *) info;

- (void) recieveVotingData;
- (void) recieveVotingResult;
- (void) recieveVotingAnswer;

@end







