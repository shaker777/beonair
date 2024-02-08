//
//  AudioController.h
//  Speakermate
//
//  Created by Alexander Troitsky on 21.08.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AudioToolbox/AudioToolbox.h>
#import <AVFoundation/AVFoundation.h>
#import <BeonairCore/CircularBuffer.h>
#import <sys/utsname.h>


// return max value for given values
#define max(a, b) (((a) > (b)) ? (a) : (b))
// return min value for given values
#define min(a, b) (((a) < (b)) ? (a) : (b))

#define kOutputBus 0
#define kInputBus 1

// our default sample rate
#define SAMPLE_RATE 44100.00

// For level meter
#define DBOFFSET -74.0
#define LOWPASSFILTERTIMESLICE .001


@protocol AudioControllerDelegate;

#pragma mark Interface
@interface AudioController : NSObject// <AVAudioSessionDelegate>
{
    id<AudioControllerDelegate>     audioControllerDelegate;
    AVAudioSession                  *mySession;
    NSString                        *currentMode;

    NSString                        *recordingFilePath;
    int                             fileDuration;
    BOOL                            isPlaying;
    BOOL                            interruptedDuringPlayback;
    BOOL                            inputDeviceIsAvailable;

    @public
    AudioComponentInstance          audioUnit;
    ExtAudioFileRef                 myRecordFile;
    BOOL                            allowLocalRecording;
    BOOL                            allowRemoteRecording;
    BOOL                            isRecording;
    
    AudioStreamBasicDescription     myAudioFormat;
    
    UInt32                          numOutputPackets;
    SInt64                          outputFilePos;
    AudioFileID                     destinationFileID;

    UInt8                           *outputBuffer;
    UInt32                          outputBufferSize;
    
    void                            *sourceBuffer;
    UInt32                          inputSizePerPacket;
    
    CircularBuffer                  *inCircularBuffer;
    CircularBuffer                  *outCircularBuffer;
    
    SInt16                          *inConversionBuffer16;
    SInt16                          *outConversionBuffer16;
    
    Float32                         decibels;
    Float32                         decibels2;
    NSArray                         *waveformData;
    
    BOOL                            cancel;
    
    BOOL                            mute;
    
}

#pragma mark Propeties

@property(nonatomic,retain)     id                          <AudioControllerDelegate> audioControllerDelegate;
@property (nonatomic)              AudioComponentInstance      audioUnit;
@property                       BOOL                        inputDeviceIsAvailable;
@property                       BOOL                        isPlaying;
@property                       BOOL                        isRecording;
@property                       int                         fileDuration;
@property                       NSString                    *currentMode;
@property                       BOOL                        interruptedDuringPlayback;
@property (readonly)            ExtAudioFileRef             myRecordFile;
@property (readonly)            AudioStreamBasicDescription myAudioFormat;

@property                       SInt16                      *inConversionBuffer16;
@property                       SInt16                      *outConversionBuffer16;
@property (nonatomic)           float                       decibels;
@property (nonatomic)           float                       decibels2;
@property                       BOOL                        cancel;
@property                       BOOL                        mute;
@property                       NSArray                      *waveformData;

#pragma mark Methods

- (id) initWithMode:(NSString *)mode withFilePath:(NSString *)soundFilePath
        withAllowLocalRecord:(BOOL)allowLocalRec
        withAllowRemoteRecord:(BOOL)allowRemoteRec;
- (void) setupAudioSession;
- (void) closeAudioSession;
- (float) getDuration;
- (void) setupAudioProcessor;
- (void) start;
- (void) stop;
- (void) sendAudioData:(AudioBufferList*) audioBufferList;
- (void) recieveAudioData:(NSData *)audioData;
- (void) localRecordToFile:(AudioBufferList*) audioBufferList;
- (void) remoteRecordToFile:(NSData *)audioData;
- (void) checkInputDevice;
- (NSString*) machineName;
- (void) muteVolume;
- (NSArray *) generateWaveform: (SInt16 *) vector withLenght:(int) length;

@end


@protocol AudioControllerDelegate <NSObject>

- (void) sendUDP:(NSData *)audioData;

@end


