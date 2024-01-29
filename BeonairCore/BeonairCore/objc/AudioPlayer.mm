//
//  AudioPlayer.mm
//  Speakermate
//
//  Created by Александр Троицкий on 05.08.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "AudioPlayer.h"
#import <UIKit/UIKit.h>

// amount to skip on rewind or fast forward
#define SKIP_TIME 1.0
// amount to play between skips
#define SKIP_INTERVAL .2

@implementation AudioPlayer
@synthesize player, audioPlayerDelegate, levelValue, playerTimer, mute;

#pragma mark Setup

-(id) initWithFilePath:(NSString *) filePath
{
    self = [super init];
    if (self)
    {
        NSError * error;
        
        [self registerForBackgroundNotifications];
        
        updateTimer = nil;
        rewTimer = nil;
        ffwTimer = nil;
        
        mute = NO;
                
        // File path
       
        NSURL *soundFileURL = [NSURL fileURLWithPath:filePath];
       
        NSError *audioSessionError = nil;
        mySession = [AVAudioSession sharedInstance];
        [mySession setCategory: AVAudioSessionCategoryPlayback error: &audioSessionError];
        
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(audioSessionWasInterrupted:) name:AVAudioSessionInterruptionNotification object:nil];
        
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(audioSessionRouteChanged:) name:AVAudioSessionRouteChangeNotification object:nil];
        [mySession setActive:YES error:&audioSessionError];
        
        // Player Setup
        player = [[AVAudioPlayer alloc] initWithContentsOfURL:soundFileURL error:&error];
        player.meteringEnabled = YES;
        player.delegate = self;
        [player setVolume:1.0];
        
        if (!playerTimer)
        {
            playerTimer = [NSTimer scheduledTimerWithTimeInterval:0.001
                                                           target:self selector:@selector(monitorAudioPlayer)
                                                         userInfo:nil
                                                          repeats:YES];
        }
        
    }
    return self;
}

#pragma mark - Notifications

// Route change
- (void)audioSessionRouteChanged:(NSNotification *)notification {
    if ([notification.name isEqualToString:AVAudioSessionRouteChangeNotification]) {
        NSLog(@"Route changed notification");
        
        NSNumber* reasonValue = [notification.userInfo valueForKey:AVAudioSessionRouteChangeReasonKey];
        int reason = [reasonValue intValue];
        if (reason == kAudioSessionRouteChangeReason_OldDeviceUnavailable) {
            [self pause];
        }
    }
}


// Interruption
- (void)audioSessionWasInterrupted:(NSNotification *)notification {
    if ([notification.name isEqualToString:AVAudioSessionInterruptionNotification]) {
        NSLog(@"Interruption notification");
        
        if ([[notification.userInfo valueForKey:AVAudioSessionInterruptionTypeKey] isEqualToNumber:[NSNumber numberWithInt:AVAudioSessionInterruptionTypeBegan]]) {
            NSLog(@"InterruptionTypeBegan");
            if (inBackground)
            {
                [self updateViewForPlayerStateInBackground:self.player];
            }
            else
            {
                [self updateViewForPlayerState:self.player];
            }
        } else {
            NSLog(@"InterruptionTypeEnded");
        }
    }
}

#pragma mark Methods

- (void) muteVolume
{
    if (!mute) {
        player.volume = 0;
    }
    else {
        player.volume = 1;
    }
    mute = !mute;
}

-(void) monitorAudioPlayer
{
    [player updateMeters];
    
    for (int i=0; i<player.numberOfChannels; i++)
    {
        //Log the peak and average power
        double percentage = pow (10, (0.05 * [player averagePowerForChannel:i]));
        ////NSLog(@"Level: %f", percentage);
        [self.audioPlayerDelegate updateCurrentLevelforPlayer:percentage];
    }
}




////////////////////////////////////////////////////
-(void)updateCurrentTimeForPlayer:(AVAudioPlayer *)p
{
    [audioPlayerDelegate updateCurrentTime:p.currentTime];
}

- (void)updateCurrentTime
{
	[self updateCurrentTimeForPlayer:self.player];
}

- (void)updateViewForPlayerState:(AVAudioPlayer *)p
{
	[self updateCurrentTimeForPlayer:p];
    
	if (updateTimer)
		[updateTimer invalidate];
    
	if (p.playing)
	{
		updateTimer = [NSTimer scheduledTimerWithTimeInterval:.01 target:self selector:@selector(updateCurrentTime) userInfo:p repeats:YES];
	}
	else
	{
		updateTimer = nil;
	}
	
}

- (void)updateViewForPlayerStateInBackground:(AVAudioPlayer *)p
{
	[self updateCurrentTimeForPlayer:p];
	[audioPlayerDelegate updateButton];
}



-(void) play
{
	[player prepareToPlay];
	[player play];
    [audioPlayerDelegate updateButton];
    [self updateViewForPlayerState:self.player];
}
-(void) pause
{
    if (player.playing)
    {
        [player pause];
    }
    [audioPlayerDelegate updateButton];
    [self updateViewForPlayerState:self.player];
}
-(void) stop
{
    [player stop];
    self.player.currentTime = 0;
    [audioPlayerDelegate updateButton];
    [self updateViewForPlayerState:self.player];
}


-(void) rewind
{
    AVAudioPlayer *p = rewTimer.userInfo;
	p.currentTime-= SKIP_TIME;
	[self updateCurrentTimeForPlayer:p];
}

-(void) forward
{
    AVAudioPlayer *p = ffwTimer.userInfo;
	p.currentTime+= SKIP_TIME;
	[self updateCurrentTimeForPlayer:p];
}

-(void) rewindPressed
{
    if (rewTimer) [rewTimer invalidate];
	rewTimer = [NSTimer scheduledTimerWithTimeInterval:SKIP_INTERVAL target:self selector:@selector(rewind) userInfo:player repeats:YES];
}
-(void) rewindReleased
{
    if (rewTimer) [rewTimer invalidate];
	rewTimer = nil;
}
-(void) forwardPressed
{
    if (ffwTimer) [ffwTimer invalidate];
	ffwTimer = [NSTimer scheduledTimerWithTimeInterval:SKIP_INTERVAL target:self selector:@selector(forward) userInfo:player repeats:YES];
}
-(void) forwardReleased
{
    if (ffwTimer) [ffwTimer invalidate];
	ffwTimer = nil;
}

-(void) adjustProgress: (float) progress
{
    player.currentTime = progress;
	[self updateCurrentTimeForPlayer:player];
}



- (void)dealloc
{
    player = nil;
    
    [[NSNotificationCenter defaultCenter] removeObserver: self
                                                    name: UIApplicationWillResignActiveNotification
                                                  object: nil];
    
    [[NSNotificationCenter defaultCenter] removeObserver: self
                                                    name: UIApplicationWillEnterForegroundNotification
                                                  object: nil];

}

- (void)closeAudioSession
{
    
    mySession = nil;
}


#pragma mark Delegate methods

-(void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag
{
    //NSLog(@"Finish playing");
    [audioPlayerDelegate updateButton];
}


// INTERRUPTION FOR PLAYER
/*
-(void)audioPlayerBeginInterruption:(AVAudioPlayer *)p
{
    if (inBackground)
	{
		[self updateViewForPlayerStateInBackground:p];
	}
	else
	{
		[self updateViewForPlayerState:p];
	}
    
}

-(void)audioPlayerEndInterruption:(AVAudioPlayer *)p
{
    [self play];
}
*/


#pragma mark background notifications
- (void)registerForBackgroundNotifications
{
	[[NSNotificationCenter defaultCenter] addObserver:self
											 selector:@selector(setInBackgroundFlag)
												 name:UIApplicationWillResignActiveNotification
											   object:nil];
	
	[[NSNotificationCenter defaultCenter] addObserver:self
											 selector:@selector(clearInBackgroundFlag)
												 name:UIApplicationWillEnterForegroundNotification
											   object:nil];
}

- (void)setInBackgroundFlag
{
	inBackground = true;
}

- (void)clearInBackgroundFlag
{
	inBackground = false;
}



@end
