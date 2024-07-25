//
//  Connect.m
//  Speakermate
//
//  Created by Alexander Troitsky on 13.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "LegacyAPI.h"
//#import "GCDAsyncSocket.h"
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
#include  <inttypes.h>
#import <UIKit/UIKit.h>
#import <UserNotifications/UserNotifications.h>

#if ! defined(IFT_ETHER)
#define IFT_ETHER 0x6/* Ethernet CSMACD */
#endif


#define kBroadcastHost @"228.227.226.225"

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
 


@interface RTPPacket : NSData {

}

    @property (nonatomic) NSData *packet;
    @property (nonatomic) NSData *body;

    @property (nonatomic) uint8_t version;
    @property (nonatomic) uint8_t paddingFlag;
    @property (nonatomic) uint8_t extensionFlag;
    @property (nonatomic) uint8_t csrcCount;
    @property (nonatomic) uint8_t markerFlag;
    @property (nonatomic) uint8_t payloadType;
    @property (nonatomic) uint16_t sequenceNumber;
    @property (nonatomic) uint32_t timestamp;
    @property (nonatomic) uint32_t ssrcIdentifier;

- (instancetype)initWithAudio:(NSData *)data sequenceNumber:(UInt16) sNum timestamp:(UInt32) tStamp ssrc:(UInt32) ssrcId;

@end


@implementation RTPPacket 
    @synthesize packet,body,version,paddingFlag,extensionFlag,csrcCount,markerFlag,payloadType,sequenceNumber,timestamp,ssrcIdentifier;

- (instancetype) initWithAudio:(NSData *)data sequenceNumber:(UInt16) sNum timestamp:(UInt32) tStamp ssrc:(UInt32) ssrcId
{
    self = [super init];
    if (self) {
        self.body = data;
        
        self.version = 2;
        self.paddingFlag = 0;
        self.extensionFlag = 0;
        self.csrcCount = 0;
        self.markerFlag = 0;
        self.payloadType = 8;
        self.sequenceNumber = sNum;
        self.timestamp = tStamp;
        self.ssrcIdentifier = ssrcId;
        
        NSMutableData *packetData = [NSMutableData data];
        char firstByte [8];
      
        firstByte[0] = version << 6 | paddingFlag << 5 | extensionFlag << 4 | csrcCount;
        [packetData appendBytes:firstByte length:1];
        
        char secondByte [8];
        secondByte[0] = markerFlag << 7 | (payloadType & 0x000000FF);
        [packetData appendBytes:secondByte length:1];
        
        uint16_t sequence_Number = CFSwapInt16HostToBig(sequenceNumber);
        [packetData appendBytes:&sequence_Number length:2];
        
        uint32_t time_stamp = CFSwapInt16HostToBig(timestamp);
        [packetData appendBytes:&time_stamp length:4];
        
        uint32_t ssrc_Identifier = CFSwapInt32HostToBig(ssrcIdentifier);
        [packetData appendBytes:&ssrc_Identifier length:4];
       
        //printf("\n == RTPPacket header: %d, count: %lu\n", packetData, (unsigned long)packetData.length);
        
        // audio data
        [packetData appendData:self.body];
        self.packet = packetData;
    }
    return self;
}



- (void) verifyHeader: (NSData *) headerData {
    
    UInt8 version = 0;
    [headerData getBytes:&version range:NSMakeRange(0, 1)];
    printf("version: %i\n", version);
    
    UInt8 padding = 0;
    [headerData getBytes:&padding range:NSMakeRange(2,2)];
    printf("padding: %i\n", padding);
    
    UInt8 extension = 0;
    [headerData getBytes:&extension range:NSMakeRange(3,3)];
    printf("extension: %i\n", extension);
    
    UInt8 csrc = 0;
    [headerData getBytes:&csrc range:NSMakeRange(4,7)];
    printf("csrc: %i\n", csrc);
    
    UInt8 marker = 0;
    [headerData getBytes:&marker range:NSMakeRange(8,8)];
    printf("marker: %i\n", marker);
    
    UInt8 payloadType = 0;
    [headerData getBytes:&payloadType range:NSMakeRange(9,15)];
    printf("payloadType: %i\n", payloadType);
    
    UInt16 sequenceNumber = 0;
    [headerData getBytes:&sequenceNumber range:NSMakeRange(16,31)];
    printf("sequenceNumber: %i\n", sequenceNumber);
    
    UInt32 timestamp = 0;
    [headerData getBytes:&timestamp range:NSMakeRange(32,63)];
    printf("timestamp: %i\n", timestamp);
    
    UInt32 ssrcIdentifier = 0;
    [headerData getBytes:&ssrcIdentifier range:NSMakeRange(64,95)];
    printf("ssrcIdentifier: %i\n", ssrcIdentifier);
}

- (void) printDebugInfo {
    printf("RTPPacket packet.length: %lu\n", (unsigned long)self.packet.length);
    printf("RTPPacket sequenceNumber: %i, timestamp: %i\n", self.sequenceNumber, self.timestamp);
}

/*
- (NSData *) generateHeader {
    
    payloadType = 8;
    
    return nil;
}

- (NSData *) extractAudioData:(NSData *) rtpPacket {
    
    //NSData *headerData = [rtpPacket subdataWithRange:NSMakeRange(0, 12)];
    
    NSMutableData *aData = [NSMutableData dataWithData:rtpPacket];
    [aData replaceBytesInRange:NSMakeRange(0, 12) withBytes:NULL length:0];
    return aData;
}
*/

@end





@implementation LegacyAPI
@synthesize _mode, delegate, connectedSockets, streamName, sessionSetupData,sessionSetupDataToSend, sendedPackets, recievedPackets, receivedVotingData, localIP, udpSocket_server_audio, udpSocket_server_control, udpSocket_client_audio, udpSocket_client_control;


- (instancetype)init {
    if(self = [super init]){
        
    }
    return self;
}


#pragma mark - Check IP
- (NSString *) localWiFiIPAddress {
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
            if (cursor->ifa_addr->sa_family == AF_INET && (cursor->ifa_flags & IFF_LOOPBACK) == 0)
            {
                NSString *name = [NSString stringWithUTF8String:cursor->ifa_name];
                //NSLog(@"Network name: %@",name);
                if ([name isEqualToString:@"en0"] || [name isEqualToString:@"en1"]) // Wi-Fi adapter
                {
                    address = [NSString stringWithUTF8String:inet_ntoa(((struct sockaddr_in *)cursor->ifa_addr)->sin_addr)];
                    break;
                }
            }
            cursor = cursor->ifa_next;
        }
        freeifaddrs(addrs);
    }
    NSLog(@"localIP: %@",address);
    self.localIP = address;
    return self.localIP;
}


#pragma mark -
#pragma mark SERVER methods

- (void) setupSession
{
    self.sendedPackets = 0;
    
    NSError *err = nil;
    sessionSetupDataToSend = [NSMutableDictionary dictionaryWithDictionary:sessionSetupData];
    
    // set sample rate
    NSNumber *sampleRateNum = [NSNumber numberWithFloat:16000];
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"sampleRate"]) {
            sampleRateNum = [[NSUserDefaults standardUserDefaults] objectForKey:@"sampleRate"];}
    [sessionSetupDataToSend setObject:sampleRateNum forKey:@"sampleRate"];
        
    [sessionSetupDataToSend setObject:[NSString stringWithFormat:@"%@", @0] forKey:@"subStream"];
    if ([_mode isEqualToString:@"TRANSLATE"]) {
        [sessionSetupDataToSend setObject:[NSString stringWithFormat:@"%@", @1] forKey:@"subStream"];
        // Get speaker host
        NSString *host = sessionSetupData[@"speaker"]; //[NSString stringWithFormat:@"%s",inet_ntoa(socketAddress->sin_addr)];
        if (host) {[sessionSetupDataToSend setObject:host forKey:@"speaker"];}
    }
    
    //OPEN UDP SOCKETS ============
    // Control
    self.udpSocket_server_control = [[GCDAsyncUdpSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
    NSNumber *controlPortNum = @(0);
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"control_port"]) {
        controlPortNum = @([[[NSUserDefaults standardUserDefaults] objectForKey:@"control_port"] integerValue]);
    }
        
    if ([self.udpSocket_server_control bindToPort:[controlPortNum integerValue] error:&err]) {
        NSLog(@"Error udpSocket_server_control bindToPort: %@", err);
    }
    
    if (![self.udpSocket_server_control enableBroadcast:YES error:&err]) {
        NSLog(@"Error udpSocket_server_control enableBroadcast: %@", err);
    }
    if(![self.udpSocket_server_control joinMulticastGroup:kBroadcastHost error:&err]){
        NSLog(@"Error connecting to multicast group: %@", err);
    }
    if (![self.udpSocket_server_control beginReceiving:&err]){
        NSLog(@"Error beginReceiving: %@", err);
    }
    
    NSLog(@"controlPortNum: %hu", [self.udpSocket_server_control localPort]);
    
    // Audio
    self.udpSocket_server_audio = [[GCDAsyncUdpSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
    NSNumber *audioPortNum = @(0);
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"audio_port"]) {
        audioPortNum = @([[[NSUserDefaults standardUserDefaults] objectForKey:@"audio_port"] integerValue]);
    }
    
    if (![self.udpSocket_server_audio bindToPort:[audioPortNum integerValue] error:&err]) {
        NSLog(@"Error udpSocket_server_audio bindToPort: %@", err);
    }
    if (![self.udpSocket_server_audio enableBroadcast:YES error:&err]) {
        NSLog(@"Error udpSocket_server_audio enableBroadcast: %@", err);
    }
    [sessionSetupDataToSend setObject:[NSString stringWithFormat:@"%i",[self.udpSocket_server_audio localPort]] forKey:@"audio"];
    
    NSLog(@"audioPortNum: %hu", [self.udpSocket_server_audio localPort]);
    
    if ([_mode isEqualToString:@"SPEAK"]) {
        [sessionSetupDataToSend setObject:[NSString stringWithFormat:@"%i",[self.udpSocket_server_control localPort]] forKey:@"control"];
        NSString *localIP = [self localWiFiIPAddress];
        if (localIP != nil){
            [sessionSetupDataToSend setObject:localIP forKey:@"speaker"];
        } else {
            NSDictionary *userInfo = [NSDictionary dictionaryWithObject:@"Failed get local IP" forKey:NSLocalizedDescriptionKey];
            [delegate updateConnectionStatus:NO error:[NSError errorWithDomain:@"beonair" code:0 userInfo:userInfo]];
            return;
        }
    }
    
    [sessionSetupDataToSend removeObjectForKey:@"localRecording"];
    [sessionSetupDataToSend removeObjectForKey:@"streamName"];
    
    NSLog(@"sessionSetupDataToSend: %@", sessionSetupDataToSend);
}

- (NSDictionary*) txtRecordFromSetupData:(NSMutableDictionary *) sessionSetup {
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:sessionSetup
                                                       options:NSJSONWritingPrettyPrinted
                                                         error:&error];
    if (!jsonData) {
        NSLog(@"NSJSONSerialization got an error: %@", error);
        return nil;}
    
    NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];

    NSString* encryptedString = [jsonString encryptWithKey:KEY];
    return @{@"setup": encryptedString};
}


#pragma mark Send data via UDP

// for server
- (void) sendUdpAudioData:(NSData *) audioData
{
    NSInteger port = [udpSocket_server_audio localPort];// [sessionSetupDataToSend[@"audio"] integerValue];
    // NSLog(@"audioData to send size: %lu, to port: %ld\n", (unsigned long)audioData.length, port);
    
    NSData *packetToSend = [self packetWithAudioData:audioData];
    
    // printf("packetToSend size: %lu\n", (unsigned long)packetToSend.length);
    // NSLog(@"to kBroadcastHost: %@, %hu", kBroadcastHost, [udpSocket_server_audio localPort]);
    
    [udpSocket_server_audio sendData:packetToSend toHost:kBroadcastHost port:port withTimeout:-1 tag:0];
}


-(NSData *) packetWithAudioData:(NSData *) audio {
    // Sequence number
    self.sendedPackets = self.sendedPackets+1;
    UInt16 counter = self.sendedPackets;

    // Timestamp
    NSDate* measureTime = [NSDate date];
    uint32_t timestamp = [measureTime timeIntervalSince1970];
    
    // SSRC identifier
    UInt32 ssrc = arc4random()%1000;
    
    RTPPacket *rtp_packet = [[RTPPacket alloc] initWithAudio:audio sequenceNumber:counter timestamp:timestamp ssrc:ssrc];
    return rtp_packet.packet;
    
    //printf("/n preciseTimeStamp: %i\n", timestamp);
    //int myInt = (int)myTimeStamp;
   // NSMutableData *timestampData = [NSMutableData dataWithBytes: &myTimeStamp length: sizeof(myTimeStamp)];
    //printf("packetsData = %i timestampData = %f\n", counter,perciseTimeStamp);
    //[packetsData appendData:timestampData];
    //printf("=== packetsData size: %lu\n", (unsigned long)packetsData.length);
    //[packetsData appendData:audio];
}


#pragma mark -
#pragma mark CLIENT methods

- (void) connect {
    NSLog(@"Recieved sessionSetupData: %@", sessionSetupData);
    // get sample rate
    NSNumber *sampleRateNum = [NSNumber numberWithFloat:16000];
    if ([sessionSetupData objectForKey:@"sampleRate"]) {
        sampleRateNum = [sessionSetupData objectForKey:@"sampleRate"];}
    [[NSUserDefaults standardUserDefaults] setObject:sampleRateNum forKey:@"sampleRate"];
    [[NSUserDefaults standardUserDefaults] synchronize];
        
    NSString *audioPortStringValue = [sessionSetupData objectForKey:@"audio"];
    NSString *controlPortStringValue = [sessionSetupData objectForKey:@"control"];
    [self openUDPwithAudioPort:audioPortStringValue withControlPort:controlPortStringValue];

    [delegate updateConnectionStatus:YES error:nil];
}


-(void) openUDPwithAudioPort:(NSString *) audioPort withControlPort:(NSString *) controlPort
{
    NSError *error = nil;
    
    NSLog(@"openUDP audioPort: %@, controlPort: %@", audioPort, controlPort);
    
    // Audio port
    udpSocket_client_audio = [[GCDAsyncUdpSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
    
    if (![udpSocket_client_audio bindToPort:[audioPort integerValue] error:&error]){
        NSLog(@"Error binding to port: %@", error);
        return;
    }
    if(![udpSocket_client_audio joinMulticastGroup:kBroadcastHost error:&error]){
        NSLog(@"Error connecting to multicast group: %@", error);
        //return;
    }
    if (![udpSocket_client_audio beginReceiving:&error]){
        NSLog(@"Error beginReceiving: %@", error);
        return;
    }

    // Control port
    udpSocket_client_control = [[GCDAsyncUdpSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
    if (![udpSocket_client_control bindToPort:[controlPort integerValue] error:&error])
    {NSLog(@"Error binding to port: %@", error);return;}
    if(![udpSocket_client_control enableBroadcast:YES error:&error]){
        NSLog(@"Error enableBroadcast: %@", error);return;}
    if(![udpSocket_client_control joinMulticastGroup:kBroadcastHost error:&error]){
        NSLog(@"Error connecting to multicast group: %@", error);return;}
    if (![udpSocket_client_control beginReceiving:&error]){
        NSLog(@"udpSocket_client_control Error beginReceiving: %@", error);return;}
    
    NSLog(@"Listener control port: %li", [controlPort integerValue]);
    
    
    [self sendClientPingMessages];
    if ([_mode isEqualToString:@"TRANSLATE"]) {
        // [self startServer];
    }
    
}

-(void) sendClientPingMessages {
    if ([_mode isEqualToString:@"LISTEN"]) {
        for (int i = 0; i<3; i++) {
            [self sendMessage:[self pingMessage:@"listener"]];
        }
    }
    
    if ([_mode isEqualToString:@"TRANSLATE"]) {
        for (int i = 0; i<3; i++) {
            [self sendMessage:[self pingMessage:@"interpreter"]];
        }
    }
}

- (void) closeConnections {
    
    if ([_mode isEqualToString:@"LISTEN"] ){//}|| [_mode isEqualToString:@"TRANSLATE"]) {
        for (int i = 0; i<3; i++) {
            [self sendMessage:[self pingMessage:@"bye"]];
        }
        
    }
    
    if ([_mode isEqualToString:@"SPEAK"] || [_mode isEqualToString:@"TRANSLATE"]) {
        for (int i = 0; i<3; i++) {
            [self sendMessage:[self pingMessage:@"end"]];
        }
    }
    
    sessionSetupData = nil;
    
    [udpSocket_server_audio close];
    udpSocket_server_audio = nil;
    [udpSocket_server_control closeAfterSending];
    udpSocket_server_control = nil;
    
    [udpSocket_client_audio close];
    udpSocket_client_audio = nil;
    [udpSocket_client_control closeAfterSending];
    udpSocket_client_control = nil;
}

- (NSDictionary *) decryptData:(NSString *) data {
    NSString *decoded = [data decryptWithKey:KEY];
    
    if(!decoded){
        NSLog(@"FAILED DECRYPT DATA");
        return nil;}
    
    NSData* decryptedStringData = [decoded dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary* receivedData = (NSDictionary*)[NSJSONSerialization JSONObjectWithData:decryptedStringData options:0 error:nil];
    return receivedData;
}

- (NSData *) encryptData:(NSDictionary *) data {
    NSMutableDictionary *dictionaryToSend = [NSMutableDictionary dictionaryWithDictionary:data];
    NSString *terminatorString = @"\r\n";
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dictionaryToSend
                                                       options:NSJSONWritingPrettyPrinted
                                                         error:&error];
    if (!jsonData) {
        NSLog(@"Got an error: %@", error);
        return nil;
    }
    NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    
    NSString* encryptedString = [jsonString encryptWithKey:KEY];
    NSString* stringToSend = [NSString stringWithFormat:@"%@%@",encryptedString, terminatorString];
    
    NSData* messageData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];
    return messageData;
}


#pragma mark For messages

- (void) sendTextMessage:(NSDictionary *) newMessage {
    NSLog(@"%@", newMessage);
    for (int i = 0; i<3; i++) {
        [self sendMessage:newMessage];
    }
}

- (void) sendMessage:(NSDictionary *) newMessage
{
    
    NSLog(@"Send message: %@", newMessage);
    
    //message
    NSMutableDictionary *dictionaryToSend = [NSMutableDictionary dictionaryWithDictionary:newMessage];
    // packets separator
    NSString *terminatorString = @"\r\n";
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dictionaryToSend
                                                       options:NSJSONWritingPrettyPrinted
                                                         error:&error];
    
    if (! jsonData) {
        NSLog(@"Got an error: %@", error);
    } else {
        NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        
        //json encryption
        NSString* encryptedString = [jsonString encryptWithKey:KEY];
        //NSString* encryptedString = jsonString;
        NSString* stringToSend = [NSString stringWithFormat:@"%@%@",encryptedString, terminatorString];
        
        NSData* messageData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];
        
        // NSLog(@"Send message: %@", newMessage);
        
        if ([_mode isEqualToString:@"SPEAK"]) {
            [udpSocket_server_control sendData:messageData toHost:kBroadcastHost port:[udpSocket_server_control localPort] withTimeout:-1 tag:1];
        }
        else if ([_mode isEqualToString:@"LISTEN"] || [_mode isEqualToString:@"TRANSLATE"]) {
            
            [udpSocket_client_control sendData:messageData toHost:kBroadcastHost port:[udpSocket_client_control localPort] withTimeout:-1 tag:1];}
    }
}


#pragma mark For incoming data

- (void) showNotification:(NSMutableDictionary *) newMessage isVoting:(BOOL) voting finishedVotingResult:(NSString *) answer {
    if (voting) {
        UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
        content.title = NSLocalizedString(@"Voting", nil);
        content.body = newMessage[@"questionText"];
        content.sound = [UNNotificationSound defaultSound];
        content.userInfo = newMessage;
        
        content.categoryIdentifier = @"ACTIONABLE1";
        if ([newMessage[@"answerType"] boolValue] == YES) {
            content.categoryIdentifier = @"ACTIONABLE2";
        }
        
        UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:@"votingNotification"
                                                                              content:content
                                                                              trigger:nil];
        UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
        [center setNotificationCategories:NSSet.alloc.init];
        [center addNotificationRequest:request withCompletionHandler:^(NSError * _Nullable error) {
            if (error) {
                NSLog(@"Failed add Notification Request!");
            }
        }];
    } else if (answer != nil) {
        UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
        content.title = newMessage[@"question"];
        content.body = answer;
        content.sound = [UNNotificationSound defaultSound];
        content.userInfo = newMessage;
        
        UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:@"votingResultNotification"
                                                                              content:content
                                                                              trigger:nil];
        UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
        [center addNotificationRequest:request withCompletionHandler:^(NSError * _Nullable error) {
            if (error) {
                NSLog(@"Failed add Notification Request!");
            }
        }];
    } else {
        UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
        content.title = newMessage[@"name"];
        content.body = newMessage[@"message"];
        content.sound = [UNNotificationSound defaultSound];
        content.userInfo = newMessage;
        
        UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:@"messageNotification"
                                                                              content:content
                                                                              trigger:nil];
        UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
        [center addNotificationRequest:request withCompletionHandler:^(NSError * _Nullable error) {
            if (error) {
                NSLog(@"Failed add Notification Request!");
            }
        }];
    }
}

// for client and server
- (void) messageReceived:(NSMutableDictionary *) newMessage
{
    NSLog(@"messageReceived: %@", newMessage);
    NSString *idString = [newMessage objectForKey:@"id"];
    //NSLog(@"messageReceived -- ID: %@", idString);
    
    if ([idString isEqualToString:@"message"]) {
        if (![_mode isEqualToString:@"SPEAK"]) {
            return;
        }
        // Process message
        //receivedMessage = [NSMutableDictionary dictionaryWithDictionary:newMessage];
        if (!self.messages) {
            self.messages = [NSMutableSet new];
        }
        if (![self.messages containsObject:newMessage]) {
            [self.messages addObject:newMessage];
            [delegate updateMessagesList:newMessage];
        }
        
        // Show notification in bg
        UIApplicationState state = [[UIApplication sharedApplication] applicationState];
        if (state != UIApplicationStateActive) {
            UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
            [center requestAuthorizationWithOptions:(UNAuthorizationOptionBadge | UNAuthorizationOptionSound | UNAuthorizationOptionAlert)
                                  completionHandler:^(BOOL granted, NSError * _Nullable error) {
                                      if (!error) {
                                          NSLog(@"request authorization succeeded!");
                                          if (granted) {
                                              [self showNotification:newMessage isVoting:NO finishedVotingResult:nil];
                                          }
                                      }
                                  }];
        }
    }
    
    else if ([idString isEqualToString:@"votingData"]) {
        // Process voting data
        if (![_mode isEqualToString:@"TRANSLATE"]) {
            receivedVotingData = newMessage;
            
            // Show notification in bg
            UIApplicationState state = [[UIApplication sharedApplication] applicationState];
            if (state != UIApplicationStateActive) {
                UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
                [center requestAuthorizationWithOptions:(UNAuthorizationOptionBadge | UNAuthorizationOptionSound | UNAuthorizationOptionAlert)
                                      completionHandler:^(BOOL granted, NSError * _Nullable error) {
                                          if (!error) {
                                              NSLog(@"request authorization succeeded!");
                                              if (granted) {
                                                  [self showNotification:newMessage isVoting:YES finishedVotingResult:nil];
                                              }
                                          }
                                      }];
            }
            else {
                [delegate recieveVotingData];
            }
        }
    }
    else if ([idString isEqualToString:@"finishedVotingResult"]) {
        receivedVotingData = newMessage;
        // Show notification in bg
        UIApplicationState state = [[UIApplication sharedApplication] applicationState];
        if (state != UIApplicationStateActive) {
            NSMutableArray *answerTypeArray  = [[NSMutableArray alloc] init];
            [answerTypeArray addObject:NSLocalizedString(@"Answered yea", nil)];
            [answerTypeArray addObject:NSLocalizedString(@"Answered nay", nil)];
            if ([[newMessage objectForKey:@"answerType"] boolValue])
            {
                [answerTypeArray addObject:NSLocalizedString(@"Abstained", nil)];
            }
            
            // Setup answers string
            NSMutableString *answersString = [NSMutableString stringWithFormat:@"%@: %li, %@: %li",
                                              [answerTypeArray objectAtIndex:0],
                                              (long)[[newMessage objectForKey:@"yesCount"] integerValue],
                                              [answerTypeArray objectAtIndex:1],
                                              (long)[[newMessage objectForKey:@"noCount"] integerValue]];
            if ([[newMessage objectForKey:@"answerType"] boolValue])
            {
                NSString *refrainedString = [NSString stringWithFormat:@", %@: %li",
                                             [answerTypeArray objectAtIndex:2],
                                             (long)[[newMessage objectForKey:@"refrainCount"] integerValue]];
                [answersString appendString:refrainedString];
            }
            
            UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
            [center requestAuthorizationWithOptions:(UNAuthorizationOptionBadge | UNAuthorizationOptionSound | UNAuthorizationOptionAlert)
                                  completionHandler:^(BOOL granted, NSError * _Nullable error) {
                                      if (!error) {
                                          NSLog(@"request authorization succeeded!");
                                          if (granted) {
                                              [self showNotification:newMessage isVoting:NO finishedVotingResult:answersString];
                                          }
                                      }
                                  }];
        }
        else {
           [delegate recieveVotingResult];
        }
    }
    
    else if ([idString isEqualToString:@"votingAnswer"]) {
        // Process voting answer
        receivedVotingData = newMessage;
        [delegate recieveVotingAnswer];
    }
    else if ([idString isEqualToString:@"listener"] || [idString isEqualToString:@"interpreter"] || [idString isEqualToString:@"bye"]) {
        if ([_mode isEqualToString:@"SPEAK"] || [_mode isEqualToString:@"TRANSLATE"]) {
            [self processPingMessage:newMessage];
            
            }
    }
    
    else if ([idString isEqualToString:@"end"]) {
        if ([_mode isEqualToString:@"LISTEN"] || [_mode isEqualToString:@"TRANSLATE"]) {
            //NSString *hostString = [newMessage objectForKey:@"host"];
            NSString *ipString = [newMessage objectForKey:@"ip"];
            if ([_mode isEqualToString:@"TRANSLATE"]) {
                NSString *host = sessionSetupData[@"speaker"];
                if (host && ![ipString isEqualToString:host]) {
                    return;
                }
                
                [udpSocket_server_audio close];
                udpSocket_server_audio = nil;
                [udpSocket_server_control closeAfterSending];
                udpSocket_server_control = nil;
            }
            if ([_mode isEqualToString:@"LISTEN"]) {
                [udpSocket_client_audio close];
                udpSocket_client_audio = nil;
                [udpSocket_client_control closeAfterSending];
                udpSocket_client_control = nil;
            }
            
            [delegate updateConnectionStatus:NO error:nil];
        }
    }
    
    else if ([idString isEqualToString:@"pause"]) {
        
    }
    
    else if ([idString isEqualToString:@"resume"]) {
        
    }
    
}

-(void) processPingMessage: (NSDictionary *) message {
    if (!connectedSockets) {
        connectedSockets = [NSMutableSet new];}
    
    NSString *recievedIp = message[@"ip"];
    NSString *type = message[@"id"];
    NSString *host = message[@"host"];
    NSString *localIP = [self localWiFiIPAddress];
    
    // NSLog(@"RecievedIp: %@ , host: %@, localIP: %@",recievedIp, host,localIP );
    
    
    if ([_mode isEqualToString:@"TRANSLATE"]){
        //NSLog(@"Process listeners to interpreter");
        if ([recievedIp isEqualToString:localIP]) {
            return;}
        if (![host isEqualToString:localIP]) {
            return;}
    }
    
    // count listeners
    if ([type isEqualToString:@"listener"]) {
        
        if (![connectedSockets containsObject:recievedIp]) {
            [connectedSockets addObject:recievedIp];
            [delegate updateListenersCount:connectedSockets.count];
        }
    }
    
    // bye
    else if ([type isEqualToString:@"bye"]) {
        if ([connectedSockets containsObject:recievedIp]) {
            [connectedSockets removeObject:recievedIp];
            [delegate updateListenersCount:connectedSockets.count];
        }
    }
}



#pragma mark For voting

- (void)sendVotingData:(NSDictionary *) newVotingData
{
    NSDictionary *dictionaryToSend = newVotingData;
    NSString *terminatorString = @"\r\n";
    
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dictionaryToSend
                                                       options:NSJSONWritingPrettyPrinted
                                                         error:&error];
    if (! jsonData) {
        NSLog(@"Got an error: %@", error);
    } else {
        NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        NSString* encryptedString = [jsonString encryptWithKey:KEY];
        NSString* stringToSend = [NSString stringWithFormat:@"%@%@",encryptedString, terminatorString];
        NSData* votingData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];
        
        [udpSocket_server_control sendData:votingData toHost:kBroadcastHost port:[udpSocket_server_control localPort] withTimeout:-1 tag:1];
    }
}


- (void) sendVotingAnswer:(NSDictionary *) newAnswer
{
    
    // NSLog(@"sendVotingAnswer: %@", newAnswer);
    
    NSDictionary *dictionaryToSend = newAnswer;
    NSString *terminatorString = @"\r\n";
    
    NSError *error;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dictionaryToSend
                                                       options:NSJSONWritingPrettyPrinted
                                                         error:&error];
    
    if (! jsonData) {
        NSLog(@"Got an error: %@", error);
    } else {
        NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        NSString* encryptedString = [jsonString encryptWithKey:KEY];
        NSString* stringToSend = [NSString stringWithFormat:@"%@%@",encryptedString, terminatorString];
        NSData* answerData = [stringToSend dataUsingEncoding:NSUTF8StringEncoding];
        [udpSocket_client_control sendData:answerData toHost:kBroadcastHost port:[udpSocket_client_control localPort] withTimeout:-1 tag:1];
    }
}

#pragma mark Recieve data via UDP

// for client
- (void) recieveUdpAudioData:(NSData *) audioData
{
    NSLog(@"recieveUdpAudioData");
    if ([_mode isEqualToString:@"SPEAK"]) {
        return;
    }
    
//    NSNumber *mult = @2;
//    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"mult"]) {
//        mult = [[NSUserDefaults standardUserDefaults] objectForKey:@"mult"];}
    
    //NSLog(@"LegacyAPI recieveUdpAudioData: %li", audioData.length);
    
    // process header
   // NSData *headerData = [audioData subdataWithRange:NSMakeRange(0, 12)];
   // BOOL res = [self processPacketHeader:headerData];
   // if (res) {
        //Removing from the beginning
        NSMutableData *aData = [NSMutableData dataWithData:audioData];
        [aData replaceBytesInRange:NSMakeRange(0, 12) withBytes:NULL length:0];
        
        // NSLog(@"DATA RECIEVED: %lu\n", (unsigned long)aData.length);
        [delegate recieveUdpAudioData:aData];
    //}
}

-(BOOL) processPacketHeader:(NSData *) headerData {
    NSData *packetNumberData = [headerData subdataWithRange:NSMakeRange(0, 4)];
    int packetNumber;
    [packetNumberData getBytes:&packetNumber length:sizeof(packetNumber)];
    //int value = CFSwapInt32BigToHost(*(int*)([packetNumberData bytes]));

    
    //printf("packet: %i\n", packetNumber);
    
    if (packetNumber != self.recievedPackets && packetNumber>self.recievedPackets) {
        self.recievedPackets = packetNumber;
        return YES;
    }
    
    self.recievedPackets = packetNumber;
    return NO;
    
    //if (!(packetNumber == self.recievedPackets+1)) {
    //    NSLog(@"LOST PACKET Arter: %i\n",self.recievedPackets);}
    //NSData *timestampData = [headerData subdataWithRange:NSMakeRange(4, 8)];
    
//    NSMutableData *aData = [NSMutableData dataWithData:headerData];
//    [aData replaceBytesInRange:NSMakeRange(0, 4) withBytes:NULL length:0];
//    
//    double packetTimestamp;
//    [aData getBytes:&packetTimestamp length:sizeof(packetTimestamp)];
//    
    
    
    
   
    
    //NSDate *date = [NSDate dateWithTimeIntervalSince1970:packetTimestamp/1000];
    //NSLog(@"packetsData = %i timestampData = %@\n", packetNumber,date);

    
    
    //double timestamp = (long long)([[NSDate date] timeIntervalSince1970] * 1000.0);
    //printf("timestamp: %f\n", timestamp);
    
    //struct timeval tv;
    //gettimeofday(&tv,NULL);
    //double perciseTimeStamp = tv.tv_sec + tv.tv_usec * 0.000001;
    //printf("perciseTimeStamp: %f\n", perciseTimeStamp);
    
    
    //double delay = perciseTimeStamp- packetTimestamp;
    //NSLog(@"Packet %i, delay: %f", packetNumber, delay);
}

#pragma mark UDP Socket delegate

// for client and server
- (void)udpSocket:(GCDAsyncUdpSocket *)sock didReceiveData:(NSData *)data fromAddress:(NSData *)address
withFilterContext:(id)filterContext
{
    NSLog(@"udpSocket didReceiveData from HOST: %@, PORT: %i", [GCDAsyncUdpSocket hostFromAddress:address], [GCDAsyncUdpSocket portFromAddress:address]);

    //Self data
    if ([[GCDAsyncUdpSocket hostFromAddress:address] isEqualToString:[self localWiFiIPAddress]]) {
        return;
    }

    
    // Audio data
    if (sock == udpSocket_server_audio || sock == udpSocket_client_audio) {
        [self recieveUdpAudioData:data];
    } else if (sock == udpSocket_server_control || sock == udpSocket_client_control) {
        NSString *recievedDataString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        NSString* decryptedString = [recievedDataString decryptWithKey:KEY];
        if (!decryptedString) {
            return;}
        NSData* dataFromDecodedString = [decryptedString dataUsingEncoding:NSUTF8StringEncoding];
        NSDictionary* setupDictionary = [NSJSONSerialization JSONObjectWithData:dataFromDecodedString options:0 error:nil];
        NSMutableDictionary *info = [NSMutableDictionary dictionaryWithDictionary:setupDictionary];

        [info setObject:[GCDAsyncUdpSocket hostFromAddress:address] forKey:@"ip"];

        NSLog(@"IT'S CONTROL DATA: %@", info);
        
        //NSString *output = [NSString stringWithFormat:@"%@ - %@", info[@"ip"], info[@"id"]];
        [self messageReceived:info];
    }
}


-(NSDictionary *) pingMessage: (NSString *)message {
    NSMutableDictionary *newMessageObject = [[NSMutableDictionary alloc] init];
    [newMessageObject setObject:message forKey:@"id"];
    /*
    NSString *host = [self localWiFiIPAddress];
    if (host == nil) {
        return nil;
    }
    [newMessageObject setObject:host forKey:@"host"];
    return (NSDictionary *) newMessageObject;
    */
    
    NSString *host = nil;
    if ([_mode isEqualToString:@"LISTEN"]) {
        host = sessionSetupData[@"speaker"];
        if (host) {[newMessageObject setObject:host forKey:@"host"];}
    }
    else if ([_mode isEqualToString:@"TRANSLATE"]) {
        host = [self localWiFiIPAddress];
        if (host == nil) {
            return nil;
        }
        [newMessageObject setObject:host forKey:@"host"];
    }
    return (NSDictionary *) newMessageObject;
}

- (void)udpSocket:(GCDAsyncUdpSocket *)sock didSendDataWithTag:(long)tag
{
    NSLog(@"udpSocket didSendDataWithTag: %li", tag);
}


@end


