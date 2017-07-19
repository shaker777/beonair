//
//  AudioController.m
//  Speakermate
//
//  Created by Alexander Troitsky on 21.08.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "AudioController.h"
#pragma mark -
#pragma mark Level meter


//////////////////////////////////////////////////
float getMeanVolumeSint16( SInt16 * vector , int length )
{

    int sum;
    int i;
    int averageVolume;
    float logVolume;
    
    
    sum = 0;
    for ( i = 0; i < length ; i++ ) {
        sum += abs((int) vector[i]);
    }
    
    averageVolume = sum / length;
    
    //Сonvert to logarithm and scale log10(0->32768) into 0->1 for display

    logVolume = log10f( (float) averageVolume );
    logVolume = logVolume / log10(32768);
    
    return (logVolume);
    
}

int alaw2linear(unsigned chara_val);

#define	SIGN_BIT	(0x80)		/* Sign bit for a A-law byte. */
#define	QUANT_MASK	(0xf)		/* Quantization field mask. */
#define	NSEGS		(8)		/* Number of A-law segments. */
#define	SEG_SHIFT	(4)		/* Left shift for segment number. */
#define	SEG_MASK	(0x70)		/* Segment field mask. */

void alaw_decode(int16_t *dst, uint8_t *src, size_t len)
{
    const uint8_t *end = src + len;
    
    while (src < end) {
        *dst++ = alaw2linear(*src++);
    }
}

// Convert an A-law value to 16-bit linear PCM
int alaw2linear(unsigned a_val)
{
	int		t;
	int		seg;
    
	a_val ^= 0x55;
    
	t = (a_val & QUANT_MASK) << 4;
	seg = ((unsigned)a_val & SEG_MASK) >> SEG_SHIFT;
	switch (seg) {
        case 0:
            t += 8;
            break;
        case 1:
            t += 0x108;
            break;
        default:
            t += 0x108;
            t <<= seg - 1;
	}
	return ((a_val & SIGN_BIT) ? t : -t);
}


#pragma mark -
#pragma mark Error check

static void CheckError(OSStatus error, const char *operation)
{
    if (error == noErr) return;
    char errorString[20];
    // See if it appears to be a 4-char-code
    *(UInt32 *)(errorString + 1) = CFSwapInt32HostToBig(error);
    if (isprint(errorString[1]) && isprint(errorString[2]) &&
        isprint(errorString[3]) && isprint(errorString[4])) {
        errorString[0] = errorString[5] = '\'';
        errorString[6] = '\0';
    } else
        // No, format it as an integer
        sprintf(errorString, "%d", (int)error);
    fprintf(stderr, "Error: %s (%s)\n", operation, errorString);
    exit(1);
}


#pragma mark Audio route change listener callback

void audioRouteChangeListenerCallback (
                                       void                      *inUserData,
                                       AudioSessionPropertyID    inPropertyID,
                                       UInt32                    inPropertyValueSize,
                                       const void                *inPropertyValue
                                       ) {
    
    if (inPropertyID != kAudioSessionProperty_AudioRouteChange) return;
    AudioController *audioObject = (__bridge AudioController *) inUserData;
    [audioObject checkInputDevice];
    
    if (audioObject.inputDeviceIsAvailable == YES) {
        if (NO == audioObject.isPlaying) {
            //NSLog (@"Audio route change while application audio is stopped.");
            [[NSNotificationCenter defaultCenter] postNotificationName: @"inputDeviceIsAvailableNotification" object: audioObject];
            return;
        
        } else {
        
        // Determine the specific type of audio route change that occurred.
        CFDictionaryRef routeChangeDictionary = inPropertyValue;
        
        CFNumberRef routeChangeReasonRef =
        CFDictionaryGetValue (
                              routeChangeDictionary,
                              CFSTR (kAudioSession_AudioRouteChangeKey_Reason)
                              );
        SInt32 routeChangeReason;
        CFNumberGetValue (
                          routeChangeReasonRef,
                          kCFNumberSInt32Type,
                          &routeChangeReason
                          );
        
        if (routeChangeReason == kAudioSessionRouteChangeReason_OldDeviceUnavailable) {
            [[NSNotificationCenter defaultCenter] postNotificationName: @"PlaybackStateDidChangeNotification" object: audioObject];
            
        }
    }
    }
    
    else if (audioObject.inputDeviceIsAvailable == NO) {
       
        [audioObject stop];
        [[NSNotificationCenter defaultCenter] postNotificationName: @"inputDeviceIsAvailableNotification" object: audioObject];
    }
}

#pragma mark Recording callback

static OSStatus recordingCallback(void *inRefCon,
                                  AudioUnitRenderActionFlags *ioActionFlags,
                                  const AudioTimeStamp *inTimeStamp,
                                  UInt32 inBusNumber,
                                  UInt32 inNumberFrames,
                                  AudioBufferList *ioData) {
    
    AudioBuffer buffer;
    OSStatus status;

    AudioController *audioController = (__bridge AudioController*) inRefCon;
    
    buffer.mDataByteSize = inNumberFrames * (audioController->myAudioFormat.mBytesPerPacket); // sample size
    buffer.mNumberChannels = 1; // one channel
	buffer.mData = malloc( inNumberFrames * (audioController->myAudioFormat.mBytesPerPacket) ); // buffer size
	
	AudioBufferList bufferList;
	bufferList.mNumberBuffers = 1;
	bufferList.mBuffers[0] = buffer;
    
    status = AudioUnitRender([audioController audioUnit], ioActionFlags, inTimeStamp, inBusNumber, inNumberFrames, &bufferList);
    
    //printf("recordingCallback: %u - size %u\n", (unsigned int)buffer.mData, (unsigned int)buffer.mDataByteSize);
        
    [audioController->outCircularBuffer produceToBuffer:buffer.mData ofLength: buffer.mDataByteSize];
    
    // For level meter
    SInt16 *sampleBuffer16 = audioController.outConversionBuffer16;
    alaw_decode(sampleBuffer16, bufferList.mBuffers[0].mData, inNumberFrames);
    audioController.decibels = getMeanVolumeSint16(sampleBuffer16, inNumberFrames);
    
    [audioController sendAudioData:&bufferList];
    // clean up the buffer
	free(bufferList.mBuffers[0].mData);
	
    return noErr;
}


static OSStatus recordingCallback_Dictaphone(void *inRefCon,
                                  AudioUnitRenderActionFlags *ioActionFlags,
                                  const AudioTimeStamp *inTimeStamp,
                                  UInt32 inBusNumber,
                                  UInt32 inNumberFrames,
                                  AudioBufferList *ioData) {
    
    AudioBuffer buffer;
    OSStatus status;
    
    AudioController *audioController = (__bridge AudioController*) inRefCon;
    
    AudioUnit rioUnit = audioController.audioUnit;
    UInt32 bus1 = 1;

    buffer.mDataByteSize = inNumberFrames * (audioController->myAudioFormat.mBytesPerPacket); // sample size
    buffer.mNumberChannels = 1; // one channel
	buffer.mData = malloc( inNumberFrames * (audioController->myAudioFormat.mBytesPerPacket) ); // buffer size
	
	AudioBufferList bufferList;
	bufferList.mNumberBuffers = 1;
	bufferList.mBuffers[0] = buffer;
    
    status = AudioUnitRender(rioUnit,
                             ioActionFlags,
                             inTimeStamp,
                             bus1,
                             inNumberFrames,
                             &bufferList);

    
    [audioController->outCircularBuffer produceToBuffer:buffer.mData ofLength: buffer.mDataByteSize];
    
    // For level meter
    SInt16 *sampleBuffer16 = audioController.outConversionBuffer16;
    alaw_decode(sampleBuffer16, bufferList.mBuffers[0].mData, inNumberFrames);
    audioController.decibels = getMeanVolumeSint16(sampleBuffer16, inNumberFrames);

    //if we are recording write the data to a file
    if (audioController->isRecording){
        ExtAudioFileWriteAsync(audioController->myRecordFile, inNumberFrames, &bufferList);
    }

    // clean up the buffer
	free(bufferList.mBuffers[0].mData);

    return noErr;
}


static OSStatus recordingCallback_Translate(void *inRefCon,
                                  AudioUnitRenderActionFlags *ioActionFlags,
                                  const AudioTimeStamp *inTimeStamp,
                                  UInt32 inBusNumber,
                                  UInt32 inNumberFrames,
                                  AudioBufferList *ioData) {
    
    AudioBuffer buffer;
    OSStatus status;
    
    AudioController *audioController = (__bridge AudioController*) inRefCon;
    
    buffer.mDataByteSize = inNumberFrames * (audioController->myAudioFormat.mBytesPerPacket); // sample size
    buffer.mNumberChannels = 1; // one channel
	buffer.mData = malloc( inNumberFrames * (audioController->myAudioFormat.mBytesPerPacket) ); // buffer size
	
	AudioBufferList bufferList;
	bufferList.mNumberBuffers = 1;
	bufferList.mBuffers[0] = buffer;
    
    if (audioController.isPlaying) {
        status = AudioUnitRender([audioController audioUnit], ioActionFlags, inTimeStamp, inBusNumber, inNumberFrames, &bufferList);
        
        // For level meter
        SInt16 *sampleBuffer16 = audioController.outConversionBuffer16;
        alaw_decode(sampleBuffer16, bufferList.mBuffers[0].mData, inNumberFrames);
        audioController.decibels = getMeanVolumeSint16(sampleBuffer16, inNumberFrames);
    
        [audioController sendAudioData:&bufferList];
        // clean up the buffer
        free(bufferList.mBuffers[0].mData);
	}
    return noErr;
}


#pragma mark Playback callback

static OSStatus playbackCallback_Speak (void *inRefCon,
								 AudioUnitRenderActionFlags *ioActionFlags,
								 const AudioTimeStamp *inTimeStamp,
								 UInt32 inBusNumber,
								 UInt32 inNumberFrames,
								 AudioBufferList *ioData) {
    
    AudioController *audioController = (__bridge AudioController*) inRefCon;
    
    AudioBuffer buffer = ioData->mBuffers[0];
    UInt32 size = buffer.mDataByteSize;
    memset(buffer.mData, 0,  size);
    
#ifdef TESTER
    [audioController->inCircularBuffer consumeBytesTo:buffer.mData OfLength:size];
#else
    [audioController->outCircularBuffer consumeBytesTo:buffer.mData OfLength:size];
#endif
    //printf("playbackCallback_Speak: %u - size %u\n", (unsigned int)buffer.mData, (unsigned int)buffer.mDataByteSize);
    
    if (audioController.mute == YES) {
        memset(buffer.mData, 0xd5,  size);
    }
    return noErr;
}

static OSStatus playbackCallback_ListenLive(void *inRefCon,
								 AudioUnitRenderActionFlags *ioActionFlags,
								 const AudioTimeStamp *inTimeStamp,
								 UInt32 inBusNumber,
								 UInt32 inNumberFrames,
								 AudioBufferList *ioData) {
    
    AudioController *audioController = (__bridge AudioController*) inRefCon;

    AudioBuffer buffer = ioData->mBuffers[0];
    UInt32 size = buffer.mDataByteSize;
    memset(buffer.mData, 0,  size);
    
    
    [audioController->inCircularBuffer consumeBytesTo:buffer.mData OfLength:inNumberFrames];
    
    //printf("playbackCallback_ListenLive: %u - size %u\n", (unsigned int)buffer.mData, (unsigned int)buffer.mDataByteSize);
        
    // For level meter
    SInt16 *sampleBuffer16 = audioController.inConversionBuffer16;
    alaw_decode(sampleBuffer16, buffer.mData, inNumberFrames);
    audioController.decibels = getMeanVolumeSint16(sampleBuffer16, inNumberFrames);
    
    if (audioController.mute == YES) {
        memset(buffer.mData, 0xd5,  size);
    }
    
    
    return noErr;
}


static OSStatus playbackCallback_Dictaphone (void *inRefCon,
                                        AudioUnitRenderActionFlags *ioActionFlags,
                                        const AudioTimeStamp *inTimeStamp,
                                        UInt32 inBusNumber,
                                        UInt32 inNumberFrames,
                                        AudioBufferList *ioData) {
    
    AudioController *audioController = (__bridge AudioController*) inRefCon;
    
    AudioBuffer buffer = ioData->mBuffers[0];
    UInt32 size = buffer.mDataByteSize;
    memset(buffer.mData, 0,  size);
        
    [audioController->outCircularBuffer consumeBytesTo:buffer.mData OfLength:size];

    if (audioController.mute == YES) {
        memset(buffer.mData, 0xd5,  size);
    }
    
    return noErr;
}

static OSStatus playbackCallback_Translate(void *inRefCon,
                                            AudioUnitRenderActionFlags *ioActionFlags,
                                            const AudioTimeStamp *inTimeStamp,
                                            UInt32 inBusNumber,
                                            UInt32 inNumberFrames,
                                            AudioBufferList *ioData) {
    
    AudioController *audioController = (__bridge AudioController*) inRefCon;
    
    AudioBuffer buffer = ioData->mBuffers[0];
    UInt32 size = buffer.mDataByteSize;
    
    [audioController->inCircularBuffer consumeBytesTo:buffer.mData OfLength:inNumberFrames];
    
    // For level meter
    SInt16 *sampleBuffer16 = audioController.inConversionBuffer16;
    alaw_decode(sampleBuffer16, buffer.mData, inNumberFrames);
    audioController.decibels2 = getMeanVolumeSint16(sampleBuffer16, inNumberFrames);
    
    if (audioController.mute == YES) {
        memset(buffer.mData, 0xd5,  size);
    }
    
    return noErr;
}



////////////////////////////////////////////////////////////////////////////////////////////////////////


#pragma mark -
#pragma mark implementation

@implementation AudioController

@synthesize audioControllerDelegate,
            inputDeviceIsAvailable,
            isRecording,
            isPlaying,
            fileDuration,
            currentMode,
            audioUnit,
            interruptedDuringPlayback,
            decibels,
            decibels2,
            myRecordFile,
            myAudioFormat,
            inConversionBuffer16,
            outConversionBuffer16,
            cancel,
            mute;

#pragma mark -
#pragma mark Init


- (id) initWithMode:(NSString *)mode withFilePath:(NSString *)soundFilePath withAllowLocalRecord:(BOOL)allowLocalRec withAllowRemoteRecord:(BOOL)allowRemoteRec
{
    self = [super init];
    if (!self) return nil;
    
    self.interruptedDuringPlayback = NO;
    mute = NO;
    
    currentMode = mode;
    allowLocalRecording = allowLocalRec;
    allowRemoteRecording = allowRemoteRec;
    recordingFilePath = soundFilePath;
    
    isPlaying = NO;
    isRecording = YES;
    outputFilePos = 0;
    cancel = NO;

    float sampleRate = 16000;
    
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"sampleRate"]) {
        NSNumber *sampleRateNum = [[NSUserDefaults standardUserDefaults] objectForKey:@"sampleRate"];
        sampleRate = [sampleRateNum floatValue];
    }
    
    
    // ALaw
    myAudioFormat.mSampleRate         = sampleRate;
    myAudioFormat.mFormatID           = kAudioFormatALaw;
    myAudioFormat.mFormatFlags        = kAudioFormatFlagIsPacked | kAudioFormatFlagIsSignedInteger;
    myAudioFormat.mFramesPerPacket    = 1;
    myAudioFormat.mChannelsPerFrame   = 1;
    myAudioFormat.mBitsPerChannel     = 8;
    myAudioFormat.mBytesPerPacket     = 1;
    myAudioFormat.mBytesPerFrame      = 1;
    
    
    /*
    // wav
    myAudioFormat.mSampleRate = 16000;
    myAudioFormat.mFormatID = kAudioFormatLinearPCM;
    myAudioFormat.mFramesPerPacket = 1;
    myAudioFormat.mChannelsPerFrame = 1;
    myAudioFormat.mBytesPerFrame = myAudioFormat.mChannelsPerFrame * sizeof(short);
    myAudioFormat.mBytesPerPacket = myAudioFormat.mChannelsPerFrame * sizeof(short);
    myAudioFormat.mBitsPerChannel = 16;
    myAudioFormat.mReserved = 0;
    myAudioFormat.mFormatFlags = kAudioFormatFlagIsPacked | kAudioFormatFlagIsSignedInteger;
    */
    

   
    /*
    myAudioFormat.mSampleRate = 16000.0;
    myAudioFormat.mFormatID = kAudioFormatLinearPCM;
    myAudioFormat.mFramesPerPacket = 1;
    myAudioFormat.mChannelsPerFrame = 1;
    myAudioFormat.mBytesPerFrame = myAudioFormat.mChannelsPerFrame * sizeof(Float32);
    myAudioFormat.mBytesPerPacket = myAudioFormat.mFramesPerPacket * myAudioFormat.mBytesPerFrame;
    myAudioFormat.mBitsPerChannel = sizeof(Float32) * 8;
    myAudioFormat.mReserved = 0;
    myAudioFormat.mFormatFlags =  kAudioFormatFlagIsSignedInteger | kAudioFormatFlagsNativeEndian | kAudioFormatFlagIsPacked | kAudioFormatFlagIsNonInterleaved;
    */
    
    
    ////NSLog(@"My audio format:");
    //[self printASBD:myAudioFormat];
    
    // ----------------------------------------------------------------------------------------
    
    [self setupAudioSession];
    
    
    int bufLenght = 8;
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"buffer_size"]) {
        NSNumber *bufNum = [[NSUserDefaults standardUserDefaults] objectForKey:@"buffer_size"];
        bufLenght = [bufNum intValue];}
    
    
    
    inCircularBuffer = [[CircularBuffer alloc] initWithLength:bufLenght*1024];
    outCircularBuffer = [[CircularBuffer alloc] initWithLength:bufLenght*1024];
    inConversionBuffer16 = (void *) malloc(512 * sizeof(SInt16));
    outConversionBuffer16 = (void *) malloc(512 * sizeof(SInt16));
    
    NSLog(@"Buffer lenght: %i", inCircularBuffer.availableBytes);
    
    
    
    if ([currentMode isEqualToString:@"SPEAK"] || [currentMode isEqualToString:@"VOICE_RECORDER"]) {
        ////NSLog(@"Allow local recording: %@", [NSString stringWithFormat:@"%@",[NSNumber numberWithBool:allowLocalRecording]]);
        if (allowLocalRecording || [currentMode isEqualToString:@"VOICE_RECORDER"])
        {
            [self record];
        }
    }

    if ([mode isEqualToString:@"LISTEN_LIVE"]) {
        ////NSLog(@"Allow remote recording: %@", [NSString stringWithFormat:@"%@",[NSNumber numberWithBool:allowRemoteRecording]]);
        if (allowRemoteRecording)
        {
            [self record];
        }
        isRecording = NO;
    }
    
    [self setupAudioProcessor];
    
    [self registerForNotifications];

	return self;
}

#pragma mark -
#pragma mark Setup

- (void) setupAudioSession {
    
    mySession = [AVAudioSession sharedInstance];
    NSError *audioSessionError = nil;
    [mySession setCategory:AVAudioSessionCategoryPlayAndRecord
               withOptions:AVAudioSessionCategoryOptionAllowBluetooth
                     error:&audioSessionError];
    
    // Set hardware buffer
    Float32 preferredBufferSize = [self getHardwareBufferDuration];
    [mySession setPreferredIOBufferDuration:preferredBufferSize error:nil];

    [self checkInputDevice];
    
    if(!inputDeviceIsAvailable)
    {
        isRecording = NO;
        isPlaying = NO;
        [mySession setCategory:AVAudioSessionCategoryPlayback error:&audioSessionError];
    }


    [mySession setActive:YES error:&audioSessionError];
    
}

- (void) registerForNotifications {
    [[NSNotificationCenter defaultCenter] addObserver: self
                                             selector: @selector (restoreAudioSession)
                                                 name: @"UIApplicationDidBecomeActiveNotification"
                                               object: nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(audioSessionWasInterrupted:)
                                                 name:AVAudioSessionInterruptionNotification
                                               object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(audioSessionRouteChanged:)
                                                 name:AVAudioSessionRouteChangeNotification
                                               object:nil];
}

- (void) unregisterForNotifications {
    
    [[NSNotificationCenter defaultCenter] removeObserver: self
                                                    name: @"UIApplicationDidBecomeActiveNotification"
                                                  object: nil];
    
    [[NSNotificationCenter defaultCenter] removeObserver: self
                                                    name: AVAudioSessionInterruptionNotification
                                                  object: nil];
    
    [[NSNotificationCenter defaultCenter] removeObserver: self
                                                    name: AVAudioSessionRouteChangeNotification
                                                  object: nil];
}


#pragma mark - Notifications

// Route change
- (void)audioSessionRouteChanged:(NSNotification *)notification {
    if ([notification.name isEqualToString:AVAudioSessionRouteChangeNotification]) {
        NSLog(@"Route changed notification");
        [self checkInputDevice];
        if (self.inputDeviceIsAvailable == YES) {
            if (NO == self.isPlaying) {
                [[NSNotificationCenter defaultCenter] postNotificationName: @"inputDeviceIsAvailableNotification" object: self];
                return;
            }
            else {
                NSNumber* reasonValue = [notification.userInfo valueForKey:AVAudioSessionRouteChangeReasonKey];
                int reason = [reasonValue intValue];
                if (reason == kAudioSessionRouteChangeReason_OldDeviceUnavailable) {
                    [[NSNotificationCenter defaultCenter] postNotificationName: @"PlaybackStateDidChangeNotification" object: self];
                }
            }
        }
        else {
            [self stop];
            [[NSNotificationCenter defaultCenter] postNotificationName: @"inputDeviceIsAvailableNotification" object: self];
        }
    }
}

// Interruption
- (void)audioSessionWasInterrupted:(NSNotification *)notification {
    if ([notification.name isEqualToString:AVAudioSessionInterruptionNotification]) {
        NSLog(@"Interruption notification");
        
        if ([[notification.userInfo valueForKey:AVAudioSessionInterruptionTypeKey] isEqualToNumber:[NSNumber numberWithInt:AVAudioSessionInterruptionTypeBegan]]) {
            NSLog(@"InterruptionTypeBegan");
            
            [[NSNotificationCenter defaultCenter] postNotificationName: @"PlaybackStateDidChangeNotification" object: self];
            [[NSNotificationCenter defaultCenter] postNotificationName: @"BeginInterruptionNotification" object: self];
            
            if (isPlaying) {
                self.interruptedDuringPlayback = YES;
                self.isRecording = NO;
                [self stop];
            }
            
            
        } else {
            NSLog(@"InterruptionTypeEnded");
            
            [[NSNotificationCenter defaultCenter] postNotificationName: @"EndInterruptionNotification" object: self];
            
            NSError *endInterruptionError = nil;
            [[AVAudioSession sharedInstance] setActive: YES
                                                 error: &endInterruptionError];
            if (endInterruptionError != nil) {
                NSLog (@"Unable to reactivate the audio session after the interruption ended.");
                return;
                
            } else {
                //NSLog (@"Audio session reactivated after interruption.");
                [[NSNotificationCenter defaultCenter] postNotificationName: @"PlaybackStateDidChangeNotification" object: self];
                if (interruptedDuringPlayback) {
                    [self start];
                    self.interruptedDuringPlayback = NO;
                    self.isRecording = YES;
                    self.isPlaying = YES;
                }
            }
        }
    }
}



- (void) restoreAudioSession
{
    [[AVAudioSession sharedInstance] setActive: YES error: nil];
}

-(void) checkInputDevice
{
    inputDeviceIsAvailable = [AVAudioSession sharedInstance].inputAvailable;
}

- (void) setupAudioProcessor
{

    OSStatus status;
	
	// We define the audio component
	AudioComponentDescription desc;
	desc.componentType = kAudioUnitType_Output;
    desc.componentSubType = kAudioUnitSubType_RemoteIO;
    //desc.componentSubType = kAudioUnitSubType_VoiceProcessingIO;
	desc.componentFlags = 0; 
	desc.componentFlagsMask = 0; 
	desc.componentManufacturer = kAudioUnitManufacturer_Apple; 
	
	// find the AU component by description
	AudioComponent inputComponent = AudioComponentFindNext(NULL, &desc);
	
	// create audio unit by component
	status = AudioComponentInstanceNew(inputComponent, &audioUnit);
    	
    UInt32 flag = 1;
    
    /////////////////////////////////////////////////////////////////////////////////////////////
    
    if ([currentMode isEqualToString:@"SPEAK"]) {
        

    // define that we want record io on the input bus
	status = AudioUnitSetProperty(audioUnit,
								  kAudioOutputUnitProperty_EnableIO, // use io
								  kAudioUnitScope_Input, // scope to input
								  kInputBus, // select input bus (1)
								  &flag, // set flag
								  sizeof(flag));	
    
	// define that we want play on io on the output bus
	status = AudioUnitSetProperty(audioUnit,
								  kAudioOutputUnitProperty_EnableIO, // use io
								  kAudioUnitScope_Output, // scope to output
								  kOutputBus, // select output bus (0)
								  &flag, // set flag
								  sizeof(flag));
        
	// set the format on the output stream
	status = AudioUnitSetProperty(audioUnit,
								  kAudioUnitProperty_StreamFormat,
								  kAudioUnitScope_Output,
								  kInputBus,
								  &myAudioFormat,
								  sizeof(myAudioFormat));
        
    // set the format on the input stream
	status = AudioUnitSetProperty(audioUnit,
								  kAudioUnitProperty_StreamFormat,
								  kAudioUnitScope_Input,
								  kOutputBus,
								  &myAudioFormat,
								  sizeof(myAudioFormat));
        
    [self setSamplesValueDuringScreenLock];
	        
         
    AURenderCallbackStruct callbackStruct;
        
    // set input callback to recording callback on the input bus
	callbackStruct.inputProc = recordingCallback;
	callbackStruct.inputProcRefCon = (__bridge void *)(self);
	status = AudioUnitSetProperty(audioUnit,
                                  kAudioOutputUnitProperty_SetInputCallback,
								  kAudioUnitScope_Global,
								  kInputBus,
								  &callbackStruct,
								  sizeof(callbackStruct));
        
    // set playbackCallback as callback on our renderer for the output bus
    callbackStruct.inputProc = playbackCallback_Speak;
	callbackStruct.inputProcRefCon = (__bridge void *)(self);
	status = AudioUnitSetProperty(audioUnit,
								  kAudioUnitProperty_SetRenderCallback,
								  kAudioUnitScope_Global,
								  kOutputBus,
								  &callbackStruct,
								  sizeof(callbackStruct));
	
	flag = 0;
    
	status = AudioUnitSetProperty(audioUnit,
								  kAudioUnitProperty_ShouldAllocateBuffer,
								  kAudioUnitScope_Output,
								  kInputBus,
								  &flag,
								  sizeof(flag));
        
	
    }
    
    
    /////////////////////////////////////////////////////////////////////////////////////////////
    
     if ([currentMode isEqualToString:@"LISTEN_LIVE"]) {
         
         flag = 1;
         
         // define that we want play on io on the output bus
         status = AudioUnitSetProperty(audioUnit,
                                       kAudioOutputUnitProperty_EnableIO, // use io
                                       kAudioUnitScope_Output, // scope to output
                                       kOutputBus, // select output bus (0)
                                       &flag, // set flag
                                       sizeof(flag));
         
         // set the format on the input stream
         status = AudioUnitSetProperty(audioUnit,
                                       kAudioUnitProperty_StreamFormat,
                                       kAudioUnitScope_Input,
                                       kOutputBus,
                                       &myAudioFormat,
                                       sizeof(myAudioFormat));
         
         [self setSamplesValueDuringScreenLock];
         
         AURenderCallbackStruct callbackStruct;

         callbackStruct.inputProc = playbackCallback_ListenLive;
         callbackStruct.inputProcRefCon = (__bridge void *)(self);
         
         // set playbackCallback as callback on our renderer for the output bus
         status = AudioUnitSetProperty(audioUnit,
                                       kAudioUnitProperty_SetRenderCallback,
                                       kAudioUnitScope_Global,
                                       kOutputBus,
                                       &callbackStruct,
                                       sizeof(callbackStruct));
        
     }
    
    /////////////////////////////////////////////////////////////////////////////////////////////
    
    if ([currentMode isEqualToString:@"VOICE_RECORDER"]) {
        
        // define that we want record io on the input bus
        status = AudioUnitSetProperty(audioUnit,
                                      kAudioOutputUnitProperty_EnableIO, // use io
                                      kAudioUnitScope_Input, // scope to input
                                      kInputBus, // select input bus (1)
                                      &flag, // set flag
                                      sizeof(flag));        
        
        // define that we want play on io on the output bus
        status = AudioUnitSetProperty(audioUnit,
                                      kAudioOutputUnitProperty_EnableIO, // use io
                                      kAudioUnitScope_Output, // scope to output
                                      kOutputBus, // select output bus (0)
                                      &flag, // set flag
                                      sizeof(flag));
        
        // set the format on the output stream
        status = AudioUnitSetProperty(audioUnit,
                                      kAudioUnitProperty_StreamFormat,
                                      kAudioUnitScope_Output,
                                      kInputBus,
                                      &myAudioFormat,
                                      sizeof(myAudioFormat));
                
        // set the format on the input stream
        status = AudioUnitSetProperty(audioUnit,
                                      kAudioUnitProperty_StreamFormat,
                                      kAudioUnitScope_Input,
                                      kOutputBus,
                                      &myAudioFormat,
                                      sizeof(myAudioFormat));
        
        [self setSamplesValueDuringScreenLock];
        
        
        AURenderCallbackStruct callbackStruct;
        
        // set recording callback
        callbackStruct.inputProc = recordingCallback_Dictaphone;
        callbackStruct.inputProcRefCon = (__bridge void *)(self);
        
        // set input callback to recording callback on the input bus
        status = AudioUnitSetProperty(audioUnit,
                                      kAudioOutputUnitProperty_SetInputCallback,
                                      kAudioUnitScope_Global,
                                      kInputBus,
                                      &callbackStruct,
                                      sizeof(callbackStruct));
        
        callbackStruct.inputProc = playbackCallback_Dictaphone;
        callbackStruct.inputProcRefCon = (__bridge void *)(self);
        
        // set playbackCallback as callback on our renderer for the output bus
        status = AudioUnitSetProperty(audioUnit,
                                      kAudioUnitProperty_SetRenderCallback,
                                      kAudioUnitScope_Global,
                                      kOutputBus,
                                      &callbackStruct,
                                      sizeof(callbackStruct));
        
        flag = 0;
        
        status = AudioUnitSetProperty(audioUnit,
                                      kAudioUnitProperty_ShouldAllocateBuffer,
                                      kAudioUnitScope_Output,
                                      kInputBus,
                                      &flag,
                                      sizeof(flag));
    }
    
    if ([currentMode isEqualToString:@"TRANSLATE"]) {
        
        flag = 1;
        
        status = AudioUnitSetProperty(audioUnit,
                                      kAudioOutputUnitProperty_EnableIO, // use io
                                      kAudioUnitScope_Input, // scope to input
                                      kInputBus, // select input bus (1)
                                      &flag, // set flag
                                      sizeof(flag));
        
        // define that we want play on io on the output bus
        status = AudioUnitSetProperty(audioUnit,
                                      kAudioOutputUnitProperty_EnableIO, // use io
                                      kAudioUnitScope_Output, // scope to output
                                      kOutputBus, // select output bus (0)
                                      &flag, // set flag
                                      sizeof(flag));
        
        // set the format on the output stream
        status = AudioUnitSetProperty(audioUnit,
                                      kAudioUnitProperty_StreamFormat,
                                      kAudioUnitScope_Output,
                                      kInputBus,
                                      &myAudioFormat,
                                      sizeof(myAudioFormat));
        
        // set the format on the input stream
        status = AudioUnitSetProperty(audioUnit,
                                      kAudioUnitProperty_StreamFormat,
                                      kAudioUnitScope_Input,
                                      kOutputBus,
                                      &myAudioFormat,
                                      sizeof(myAudioFormat));
        
        [self setSamplesValueDuringScreenLock];
        
        AURenderCallbackStruct callbackStruct;
        
        // set input callback to recording callback on the input bus
        callbackStruct.inputProc = recordingCallback_Translate;
        callbackStruct.inputProcRefCon = (__bridge void *)(self);
        status = AudioUnitSetProperty(audioUnit,
                                      kAudioOutputUnitProperty_SetInputCallback,
                                      kAudioUnitScope_Global,
                                      kInputBus,
                                      &callbackStruct,
                                      sizeof(callbackStruct));
        
        callbackStruct.inputProc = playbackCallback_Translate;
        callbackStruct.inputProcRefCon = (__bridge void *)(self);
        
        // set playbackCallback as callback on our renderer for the output bus
        status = AudioUnitSetProperty(audioUnit,
                                      kAudioUnitProperty_SetRenderCallback,
                                      kAudioUnitScope_Global,
                                      kOutputBus,
                                      &callbackStruct,
                                      sizeof(callbackStruct));
        
        
    }
    /////////////////////////////////////////////////////////////////////////////////////////////
    
    isPlaying = YES;
	status = AudioUnitInitialize(audioUnit);
    
    CheckError(AudioOutputUnitStart(audioUnit),"Error Audio Unit Start");

}

-(void) setSamplesValueDuringScreenLock {
    // set the audioUnit to handle 4096 samples per slice since we want to keep rendering during screen lock
    UInt32 maxFPS = 4096;
    AudioUnitSetProperty(audioUnit, kAudioUnitProperty_MaximumFramesPerSlice, kAudioUnitScope_Global, 0,
                         &maxFPS, sizeof(maxFPS));
}




#pragma mark -
#pragma mark processing

- (void) muteVolume
{
    mute = !mute;
}



-(NSString*) machineName
{
    struct utsname systemInfo;
    uname(&systemInfo);
    
    return [NSString stringWithCString:systemInfo.machine
                              encoding:NSUTF8StringEncoding];
}

-(float) getHardwareBufferDuration
{
    return 0.02;
}


- (void) localRecordToFile:(AudioBufferList*) audioBufferList
{
    UInt32 inNumBytes = audioBufferList->mBuffers[0].mDataByteSize;
    ExtAudioFileWriteAsync(myRecordFile, inNumBytes, audioBufferList);
}

- (void) remoteRecordToFile:(NSData *)audioData
{
    UInt32 inNumBytes = (unsigned int)[audioData length];
    
    AudioBufferList recievedData;
    recievedData.mNumberBuffers = 1;
    recievedData.mBuffers[0].mNumberChannels = 1;
    recievedData.mBuffers[0].mDataByteSize = (unsigned int)[audioData length];
    recievedData.mBuffers[0].mData = (void*)[audioData bytes];
    
    ExtAudioFileWriteAsync(myRecordFile, inNumBytes, &recievedData);
}


- (void) sendAudioData:(AudioBufferList*) audioBufferList
{
    //if we are recording write the data to a file
    if (allowLocalRecording){
        if (isRecording) {
            [self localRecordToFile:audioBufferList];
        }
    }
    
    NSData *audioData = [NSData dataWithBytes:audioBufferList->mBuffers[0].mData length:audioBufferList->mBuffers[0].mDataByteSize];
    
    //NSLog(@"sendAudioData: %i", (int)[audioData length]);
    
    [self.audioControllerDelegate sendUDP:audioData];
}

- (void) recieveAudioData:(NSData *)audioData
{
    [inCircularBuffer produceToBuffer:[audioData bytes] ofLength:(int)[audioData length]];
    
    //NSLog(@"recieveAudioData: %i", (int)[audioData bytes]);
    
    //if we are recording write the data to a file
    if (allowRemoteRecording){
        if (isRecording) {
            [self remoteRecordToFile:audioData];
        }
    }
}

- (void) record
{
    NSURL *outputFileURL = [NSURL fileURLWithPath:recordingFilePath];
    CFURLRef audioFileRef = (__bridge CFURLRef) outputFileURL;    
    AudioFileTypeID fileTypeId = kAudioFileWAVEType;
	
	OSStatus err = ExtAudioFileCreateWithURL(audioFileRef, fileTypeId, &myAudioFormat, NULL, kAudioFileFlags_EraseFile, &myRecordFile);
	
	if (err == noErr){
        UInt32 size = sizeof(myAudioFormat);
		ExtAudioFileSetProperty(myRecordFile, kExtAudioFileProperty_ClientDataFormat, size, &myAudioFormat);

		ExtAudioFileWriteAsync(myRecordFile,	0, NULL);
		isRecording = true;
	}
	else{
		myRecordFile = NULL;
	}
}

- (float)getDuration
{
    AudioFileID recordFile;
    
    NSURL *myFileURL = [NSURL fileURLWithPath:recordingFilePath];
    CheckError(AudioFileOpenURL((__bridge CFURLRef)(myFileURL),
                                kAudioFileReadPermission,
                                0,
                                &recordFile),
               "AudioFileOpenWithURL failed");
    
    AudioStreamBasicDescription     recordFormat;
    UInt32 propertySize = sizeof(AudioStreamBasicDescription);
    CheckError (AudioFileGetProperty(recordFile,
                                     kAudioFilePropertyDataFormat,
                                     &propertySize, &recordFormat),
                "kAudioFilePropertyDataFormat");
    
    UInt64 nPackets;
    UInt32 propsize = sizeof(nPackets);
    CheckError (AudioFileGetProperty(recordFile,
                                     kAudioFilePropertyAudioDataPacketCount,
                                     &propsize, &nPackets),
                "kAudioFilePropertyAudioDataPacketCount");

    return (nPackets * recordFormat.mFramesPerPacket) / recordFormat.mSampleRate;
}

- (void)closeAudioSession
{
    if ([currentMode isEqualToString:@"SPEAK"] || [currentMode isEqualToString:@"TRANSLATE"] || [currentMode isEqualToString:@"VOICE_RECORDER"]) {
            [self stop];
            if (allowLocalRecording) {
                isRecording = false;
                ExtAudioFileDispose(myRecordFile);
                fileDuration = (int)[self getDuration];
            }
            if ([currentMode isEqualToString:@"VOICE_RECORDER"]){
                // end recording
                isRecording = false;
                ExtAudioFileDispose(myRecordFile);
                
                fileDuration = (int)[self getDuration];
                myRecordFile = NULL;
            }
        CheckError(AudioComponentInstanceDispose(audioUnit),"Error Audio Unit Dispose");
    }
    
    if ([currentMode isEqualToString:@"LISTEN_LIVE"]) {
        
        [self stop];
        
        if (allowRemoteRecording){
            isRecording = false;
            ExtAudioFileDispose(myRecordFile);
            fileDuration = (int)[self getDuration];
            CheckError(AudioComponentInstanceDispose(audioUnit),"Error Audio Unit Dispose");
            myRecordFile = NULL;
        }

    }
    
    [mySession setActive:NO error:nil];
    
    [self unregisterForNotifications];

}


- (void) start
{
    if (![currentMode isEqualToString:@"TRANSLATE"]){
        CheckError(AudioOutputUnitStart(audioUnit),"Error Audio Unit Start");}
    isPlaying = YES;
}

- (void) stop
{
    if (![currentMode isEqualToString:@"TRANSLATE"]){
        CheckError(AudioOutputUnitStop(audioUnit),"Error Audio Unit Stop");}
    
    isPlaying = NO;
    decibels = 0;
    decibels2 = 0;
}




 
 
#pragma mark -
#pragma mark Utility methods


- (void) printASBD: (AudioStreamBasicDescription) asbd {
    
    char formatIDString[5];
    UInt32 formatID = CFSwapInt32HostToBig (asbd.mFormatID);
    bcopy (&formatID, formatIDString, 4);
    formatIDString[4] = '\0';
    
    //NSLog (@"  Sample Rate:         %10.0f",  asbd.mSampleRate);
    //NSLog (@"  Format ID:           %10s",    formatIDString);
    //NSLog (@"  Format Flags:        %10lu",    asbd.mFormatFlags);
    //NSLog (@"  Bytes per Packet:    %10lu",    asbd.mBytesPerPacket);
    //NSLog (@"  Frames per Packet:   %10lu",    asbd.mFramesPerPacket);
    //NSLog (@"  Bytes per Frame:     %10lu",    asbd.mBytesPerFrame);
    //NSLog (@"  Channels per Frame:  %10lu",    asbd.mChannelsPerFrame);
    //NSLog (@"  Bits per Channel:    %10lu",    asbd.mBitsPerChannel);
}


#pragma mark -
#pragma mark Deallocate

- (void) dealloc {
    [self unregisterForNotifications];
}



@end







