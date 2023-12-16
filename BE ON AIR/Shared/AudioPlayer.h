//
//  AudioPlayer.h
//  Speakermate
//
//  Created by Александр Троицкий on 05.08.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <CoreAudio/CoreAudioTypes.h>
#import <AudioToolbox/AudioToolbox.h>

@protocol AudioPlayerDelegate;
@interface AudioPlayer : NSObject <AVAudioRecorderDelegate, AVAudioPlayerDelegate> //, AVAudioSessionDelegate>
{
    id<AudioPlayerDelegate> audioPlayerDelegate;
    AVAudioPlayer                       *player;
    AVAudioSession                   *mySession;
    
    NSTimer                        *updateTimer;
	NSTimer                           *rewTimer;
	NSTimer                           *ffwTimer;
    
    BOOL                           inBackground;
    
    NSTimer                        *playerTimer;
    float                            levelValue;
    BOOL                                   mute;
    
}

@property(nonatomic,retain) id<AudioPlayerDelegate> audioPlayerDelegate;
@property (nonatomic, retain)                     AVAudioPlayer *player;
@property                                          NSTimer *playerTimer;
@property (assign)                                     float levelValue;
@property                                                     BOOL mute;

-(id) initWithFilePath:(NSString *) filePath;
-(void) play;
-(void) pause;
-(void) stop;
-(void) rewindPressed;
-(void) rewindReleased;
-(void) forwardPressed;
-(void) forwardReleased;
-(void) adjustProgress: (float) progress;

- (void)registerForBackgroundNotifications;
- (void)closeAudioSession;

- (void) muteVolume;


@end

@protocol AudioPlayerDelegate <NSObject>

- (void) updateButton;
- (void) updateCurrentTime:(NSTimeInterval)currTime;
- (void) updateCurrentLevelforPlayer:(float)currLevel;

@end
