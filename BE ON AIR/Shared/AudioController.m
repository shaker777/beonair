//
//  AudioController.m
//  Speakermate
//
//  Created by Alexander Troitsky on 21.08.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "AudioController.h"
//#import <Foundation/NSObjCRuntime.h>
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
    
    //printf("\naverageVolume before scale = %i for lenght %i", averageVolume, length );
    
    // now convert to logarithm and scale log10(0->32768) into 0->1 for display

    logVolume = log10f( (float) averageVolume );
    logVolume = logVolume / log10(32768);
    
    //printf("\nVolume = %f", logVolume );
    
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
    //else {
    AudioController *audioObject = (__bridge AudioController *) inUserData;
    [audioObject checkInputDevice];
    
    if (audioObject.inputDeviceIsAvailable == YES) {
        /*
        UInt32 audioCategory = kAudioSessionCategory_PlayAndRecord;
        CheckError(AudioSessionSetProperty(kAudioSessionProperty_AudioCategory,
                                           sizeof(audioCategory),
                                           &audioCategory),
                   "couldn't set audio category");
         */
        /*
        // Enable bluetooth
        UInt32 allowBluetoothInput = 1;
        AudioSessionSetProperty (
                                 kAudioSessionProperty_OverrideCategoryEnableBluetoothInput,
                                 sizeof (allowBluetoothInput),
                                 &allowBluetoothInput
                                 );
         */
       // [[NSNotificationCenter defaultCenter] postNotificationName: @"inputDeviceIsAvailableNotification" object: audioObject];
    //}
    
    
    
    //else {
    
    // if application sound is not playing, there's nothing to do, so return.
    if (NO == audioObject.isPlaying) {
       // //NSLog (@"Audio route change while application audio is stopped.");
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
           // //NSLog (@"Audio output device was removed; stopping audio playback.");
            [[NSNotificationCenter defaultCenter] postNotificationName: @"PlaybackStateDidChangeNotification" object: audioObject];
            
        } else {
          //  //NSLog (@"A route change occurred that does not require stopping application audio.");
        }
    }
    }
    
    else if (audioObject.inputDeviceIsAvailable == NO) {
        /*
        UInt32 audioCategory = kAudioSessionCategory_MediaPlayback;
        CheckError(AudioSessionSetProperty(kAudioSessionProperty_AudioCategory,
                                           sizeof(audioCategory),
                                           &audioCategory),
                   "couldn't set audio category");
         */
        [audioObject stop];
        [[NSNotificationCenter defaultCenter] postNotificationName: @"inputDeviceIsAvailableNotification" object: audioObject];
    }
    //}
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
    [audioController->outCircularBuffer consumeBytesTo:buffer.mData OfLength:size];
    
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
    
    //NSLog(@"Current device: %@", [self machineName]);
    
    currentMode = mode;
    allowLocalRecording = allowLocalRec;
    allowRemoteRecording = allowRemoteRec;
    recordingFilePath = soundFilePath;
    
    //NSLog(@"Current mode: %@", currentMode);
    
    isPlaying = NO;
    isRecording = YES;
    outputFilePos = 0;
    cancel = NO;

#warning Sample rate change to 10000
    // ALaw
    myAudioFormat.mSampleRate         = 10000;
    myAudioFormat.mFormatID           = kAudioFormatALaw;
    myAudioFormat.mFormatFlags        = kAudioFormatFlagIsPacked | kAudioFormatFlagIsSignedInteger;
    myAudioFormat.mFramesPerPacket    = 1;
    myAudioFormat.mChannelsPerFrame   = 1;
    myAudioFormat.mBitsPerChannel     = 8;
    myAudioFormat.mBytesPerPacket     = 1;
    myAudioFormat.mBytesPerFrame      = 1;
    
    ////NSLog(@"My audio format:");
    //[self printASBD:myAudioFormat];
    
    // ----------------------------------------------------------------------------------------
    
    [self setupAudioSession];
    
    
    int bufLenght = 4;
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"buffer_size"]) {
        NSNumber *bufNum = [[NSUserDefaults standardUserDefaults] objectForKey:@"buffer_size"];
        bufLenght = [bufNum intValue];}
    
    NSLog(@"Buffer lenght: %i", bufLenght);
    
    inCircularBuffer = [[CircularBuffer alloc] initWithLength:bufLenght*1024];
    outCircularBuffer = [[CircularBuffer alloc] initWithLength:bufLenght*1024];
    inConversionBuffer16 = (void *) malloc(512 * sizeof(SInt16));
    outConversionBuffer16 = (void *) malloc(512 * sizeof(SInt16));
    
    
    
    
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
#warning AV DELEGATE HERE
    //mySession.delegate= self;
    NSError *audioSessionError = nil;
    
    [mySession setCategory:AVAudioSessionCategoryPlayAndRecord  error:&audioSessionError];
    
    // Set hardware buffer
    Float32 preferredBufferSize = [self getHardwareBufferDuration];
    CheckError(AudioSessionSetProperty(kAudioSessionProperty_PreferredHardwareIOBufferDuration,
                                           sizeof(preferredBufferSize),
                                           &preferredBufferSize),
                   "couldn't set i/o buffer duration");
    
    // Enable bluetooth
    UInt32 allowBluetoothInput = 1;
    AudioSessionSetProperty (
                             kAudioSessionProperty_OverrideCategoryEnableBluetoothInput,
                             sizeof (allowBluetoothInput),
                             &allowBluetoothInput
                             );

    [self checkInputDevice];
    
    if(!inputDeviceIsAvailable)
        {
            ////NSLog(@"Input device not available on startup");
            isRecording = NO;
            isPlaying = NO;
            
            UInt32 audioCategory = kAudioSessionCategory_MediaPlayback;
            CheckError(AudioSessionSetProperty(kAudioSessionProperty_AudioCategory,
                                               sizeof(audioCategory),
                                               &audioCategory),
                       "couldn't set audio category");
        }

    
    // Register the audio route change listener callback function with the audio session.
    AudioSessionAddPropertyListener (kAudioSessionProperty_AudioRouteChange,
                                     audioRouteChangeListenerCallback,
                                     (__bridge void *)(self)
                                     );
    
    AudioSessionSetActive(true);
    
    /*
    //-------------------------------------------------------------------------------
    // ---- For debug ---------------------------------------------------------------
    printf("\nAudio Session settings:\n");
    UInt32 category;
    UInt32 siz = sizeof(category);
    AudioSessionGetProperty(kAudioSessionProperty_AudioCategory,
                            &siz,
                            &category);
    char categoryString[5];
    UInt32 formatID = CFSwapInt32HostToBig (category);
    bcopy (&formatID, categoryString, 4);
    categoryString[4] = '\0';
    printf("AudioCategory: %s\n", categoryString);
    
    UInt32 mode;
    UInt32 sizm = sizeof(mode);
    AudioSessionGetProperty(kAudioSessionProperty_Mode,
                            &sizm,
                            &mode);
    char modeString[5];
    UInt32 fmtID = CFSwapInt32HostToBig (mode);
    bcopy (&fmtID, modeString, 4);
    modeString[4] = '\0';
    printf("Mode: %s\n", modeString);
    
    Float32 preferredBuff;
    UInt32 size = sizeof(preferredBuff);
    AudioSessionGetProperty(kAudioSessionProperty_PreferredHardwareIOBufferDuration,
                            &size,
                            &preferredBuff);
    printf("HardwareIOBufferDuration: %f\n\n", preferredBuff);
    
    //-------------------------------------------------------------------------------
    //-------------------------------------------------------------------------------
     */
    
    //return ;
}

- (void) registerForNotifications {
    [[NSNotificationCenter defaultCenter] addObserver: self
                                             selector: @selector (restoreAudioSession)
                                                 name: @"UIApplicationDidBecomeActiveNotification"
                                               object: nil];
}

- (void) unregisterForNotifications {
    
    [[NSNotificationCenter defaultCenter] removeObserver: self
                                                    name: @"UIApplicationDidBecomeActiveNotification"
                                                  object: nil];
}

- (void) restoreAudioSession
{
    //if ([[AVAudioSession sharedInstance] isActive] == NO) {
        [[AVAudioSession sharedInstance] setActive: YES error: nil];
    //}
}

-(void) checkInputDevice
{
    inputDeviceIsAvailable = [AVAudioSession sharedInstance].inputAvailable;
}

- (void) setupAudioProcessor
{
    ////NSLog(@"Audio Procesor setup.....");

    OSStatus status;
	
	// We define the audio component
	AudioComponentDescription desc;
	desc.componentType = kAudioUnitType_Output;
    //desc.componentSubType = kAudioUnitSubType_RemoteIO;
    desc.componentSubType = kAudioUnitSubType_VoiceProcessingIO;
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
    //[inCircularBuffer resetBuffer];
    
    //[self start];
    
    ////NSLog(@"Started");
}




#pragma mark -
#pragma mark processing



#pragma mark - My methods

- (void) resetAudioBuffer
{
    //NSLog(@"Reset buffer");
    [inCircularBuffer resetBuffer];
}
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
    /*
    NSString *currentDeviceType = [self machineName];
    if ([currentDeviceType isEqualToString:@"iPod3,1"] ||
        [currentDeviceType isEqualToString:@"iPhone2,1"] ||
        [currentDeviceType isEqualToString:@"iPad1,1"])
    {
        return 0.023;
    }
     */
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
    [self.audioControllerDelegate sendUDP:audioData];
    //printf("AudioController: Data sended!, size: %u\n", (unsigned int)audioBufferList->mBuffers[0].mDataByteSize);
}

- (void) recieveAudioData:(NSData *)audioData
{
    //if (isPlaying) {

    [inCircularBuffer produceToBuffer:[audioData bytes] ofLength:(int)[audioData length]];
    //printf("Data recieved!, size: %u\n", (unsigned int)[audioData length]);
    
    //if we are recording write the data to a file
    if (allowRemoteRecording){
        if (isRecording) {
            [self remoteRecordToFile:audioData];
        }
    }
    //}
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
        
        //if (inputDeviceIsAvailable == YES){
            [self stop];
            if (allowLocalRecording) {
                isRecording = false;
                ExtAudioFileDispose(myRecordFile);
                fileDuration = (int)[self getDuration];
               // //NSLog(@"Duration: %i",fileDuration);
            }
            if ([currentMode isEqualToString:@"VOICE_RECORDER"]){
                // end recording
                isRecording = false;
                ExtAudioFileDispose(myRecordFile);
                
                fileDuration = (int)[self getDuration];
                ////NSLog(@"Duration: %i",fileDuration);
                myRecordFile = NULL;
            }
        CheckError(AudioComponentInstanceDispose(audioUnit),"Error Audio Unit Dispose");
        //}
    }
    
    if ([currentMode isEqualToString:@"LISTEN_LIVE"]) {
        
        [self stop];
        
        if (allowRemoteRecording){
            isRecording = false;
            ExtAudioFileDispose(myRecordFile);
            
            fileDuration = (int)[self getDuration];
            ////NSLog(@"Duration: %i",fileDuration);
            
            CheckError(AudioComponentInstanceDispose(audioUnit),"Error Audio Unit Dispose");
            
            myRecordFile = NULL;
        }

    }
    
    AudioSessionRemovePropertyListenerWithUserData (kAudioSessionProperty_AudioRouteChange, audioRouteChangeListenerCallback, (__bridge void *)(self));
    AudioSessionSetActive(false);
    
    [self unregisterForNotifications];

}


- (void) start
{
    if (![currentMode isEqualToString:@"TRANSLATE"]){
        CheckError(AudioOutputUnitStart(audioUnit),"Error Audio Unit Start");
    }
    isPlaying = YES;
}

- (void) stop
{
    if (![currentMode isEqualToString:@"TRANSLATE"]){
        CheckError(AudioOutputUnitStop(audioUnit),"Error Audio Unit Stop");
    }
    isPlaying = NO;
    decibels = 0;
    decibels2 = 0;
}


#pragma mark -
#pragma mark Interruption Methods

- (void) beginInterruption {
    
    //NSLog (@"Audio session was interrupted.");
    
    [[NSNotificationCenter defaultCenter] postNotificationName: @"PlaybackStateDidChangeNotification" object: self];
    
    //if ([currentMode isEqualToString:@"SPEAK"] || [currentMode isEqualToString:@"TRANSLATE"]) {
        [[NSNotificationCenter defaultCenter] postNotificationName: @"BeginInterruptionNotification" object: self];
    //}
    
    if (isPlaying) {
        
        self.interruptedDuringPlayback = YES;
        self.isRecording = NO;
        [self stop];
        
        
    }
}


- (void) endInterruptionWithFlags: (NSUInteger) flags {
    if (flags & AVAudioSessionInterruptionOptionShouldResume) {
        
       // if ([currentMode isEqualToString:@"SPEAK"] || [currentMode isEqualToString:@"TRANSLATE"]) {
            [[NSNotificationCenter defaultCenter] postNotificationName: @"EndInterruptionNotification" object: self];
       // }
        
        NSError *endInterruptionError = nil;
        [[AVAudioSession sharedInstance] setActive: YES
                                             error: &endInterruptionError];
        if (endInterruptionError != nil) {
            
            //NSLog (@"Unable to reactivate the audio session after the interruption ended.");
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

}



@end







