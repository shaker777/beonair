//
//  SecondView_iPhone.h
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <MessageUI/MessageUI.h>
#import <MessageUI/MFMailComposeViewController.h>
#import "MessageView_iPhone.h"
#import "VoteView_iPhone.h"
#import "CellAction.h"
#import "AudioPlayer.h"
#import "AudioController.h"
#import <MediaPlayer/MediaPlayer.h>
#import <AudioToolbox/AudioToolbox.h>
#import <DropboxSDK/DropboxSDK.h>
#import "MBProgressHUD.h"
#import "Sharing.h"
#import "CustomAlertView.h"
#import "LocalizationSystem.h"
#import "StoreView_iPhone.h"

@protocol SecondDelegate;
@interface SecondView_iPhone : UIViewController <UINavigationBarDelegate, UITableViewDelegate, UITableViewDataSource, UIScrollViewDelegate, UIActionSheetDelegate, MFMailComposeViewControllerDelegate, AudioPlayerDelegate, AudioControllerDelegate, DBRestClientDelegate>

{
    IBOutlet UILabel        *blackBgLabel;
    IBOutlet UITableView    *actionTable;
    IBOutlet UILabel        *streamNameLabel;
    IBOutlet UILabel        *timerLabel;
    IBOutlet UILabel        *infoLabel;
    IBOutlet UIImageView    *volumeSliderBG;
    IBOutlet UISlider       *progressSlider;
    IBOutlet CellAction     *cellAction;
    IBOutlet UIButton       *micButton;
    IBOutlet UIButton       *rewindButton;
    IBOutlet UIButton       *playButton;
    IBOutlet UIButton       *forwardButton;
    IBOutlet UIButton       *muteButton;
    IBOutlet UILabel        *muteLabel;
    IBOutlet UILabel        *onAirLabel;
    IBOutlet UILabel        *recLabel;
    IBOutlet UIImageView    *screenIcon;
    IBOutlet UIView         *volumeParentView;
    IBOutlet UIView         *progressView;
    IBOutlet UIImageView    *wifiIcon;
    
    UIView                  *firstLevelMeterView;
    UIView                  *secondLevelMeterView;
    UIImageView             *greenLevel1;
    UIImageView             *greenLevel2;
    NSMutableArray          *actionArray;
    NSString                *header;
    NSString                *mode;
    NSString                *streamNameString;
    NSString                *subStreamNameString;
    NSString                *listenersString;
    NSString                *infoLabelString;
    id <SecondDelegate>     __unsafe_unretained delegate;
    MessageView_iPhone      __unsafe_unretained *messageViewController;
    NSMutableSet            *messagesArray;
    NSInteger               messagesCounter;
    VoteView_iPhone         __unsafe_unretained *voteViewController;
    NSMutableDictionary            __unsafe_unretained *sessionSetupData;
    AudioPlayer             *audioPlayer;
    NSString                *soundFilePath;
    NSString                *fileName;
    BOOL                    isPlay;
    Float32                 currentVolume;
    NSTimer                 *updateTimer;
    int                     seconds;
    AudioController         *audioController;
    NSTimer                 *timerForLevelMeter;
    BOOL                    personalHotspotMode;
    DBRestClient            *restClient;
    MBProgressHUD           *hud;
    BOOL                    votingActive;
    int                     numberOfListenersCount;
    int                     recievedAnswersCount;
    NSTimer                 *checkOnAirTimer;
    Sharing                 *sharing;
    
}

- (void) numberOfListeners:                 (NSInteger) count;
- (void) connectionStatus:                  (BOOL) status;
- (void) updateMessages:                    (NSDictionary *) newMessage;
- (void) updateTable;
- (void) updateButton;
- (void) updateCurrentTime:                 (NSTimeInterval)currTime;
- (void) updateCurrentLevelforPlayer:       (float)currLevel;
- (void) recieveUdpAudioData:                    (NSData *) audioData;
- (void) handlePlaybackStateChanged:        (id) notification;
- (void) registerForAudioObjectNotifications;
- (void) setOnAirStatus:                    (BOOL) status withName:(NSString*) name;
- (void) done;

- (IBAction) speak:                 (UIButton*)sender;
- (IBAction) play:                  (UIButton*)sender;
- (IBAction) rewindPressed:         (UIButton*)sender;
- (IBAction) rewindReleased:        (UIButton*)sender;
- (IBAction) forwardPressed:        (UIButton*)sender;
- (IBAction) forwardReleased:       (UIButton*)sender;
- (IBAction) progressSliderMoved:   (UISlider*)sender;
- (IBAction) muteVolume;

@property (nonatomic, strong)               NSString *header;
@property (nonatomic, strong)               NSString *mode;
@property (nonatomic, strong)               NSString *streamNameString;
@property (nonatomic, strong)               NSString *wifiNameString;
@property (nonatomic)               NSUInteger currentPort;
@property (nonatomic, strong)               NSString *subStreamNameString;
@property (nonatomic, strong)               NSString *soundFilePath;
@property(nonatomic, unsafe_unretained)     id <SecondDelegate> delegate;
@property (nonatomic, retain)               AudioController *audioController;
@property (nonatomic, unsafe_unretained)    MessageView_iPhone *messageViewController;
@property (nonatomic)                       NSInteger messagesCounter;
@property (nonatomic, unsafe_unretained)    NSMutableDictionary *sessionSetupData;
@property (nonatomic)                       BOOL personalHotspotMode;
@property (nonatomic)                       BOOL votingActive;
@property (nonatomic)                       int recievedAnswersCount;
@property (nonatomic, unsafe_unretained)    VoteView_iPhone *voteViewController;
@property (nonatomic,strong) MBProgressHUD *hud;

@property (nonatomic, strong) IBOutlet UITextView *debugInfoView;
@end

@protocol SecondDelegate <NSObject>

- (void)secondViewController:(SecondView_iPhone *)secondViewController didSecond:(BOOL) second;
@optional
- (void)sendUdpAudioData:(NSData *) audioData;
- (void) getOnAirStatus;
- (void) beginAudioTransfer;

@end
