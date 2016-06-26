//
//  AudioView_iPad.h
//  Speakermate
//
//  Created by Alexander Troitsky on 25.04.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <MessageUI/MessageUI.h>
#import <MessageUI/MFMailComposeViewController.h>
#import "MessageView_iPad.h"
#import "VoteView_iPad.h"
#import "CellAction.h"
#import "AudioPlayer.h"
#import "AudioController.h"
#import <MediaPlayer/MediaPlayer.h>
#import <AudioToolbox/AudioToolbox.h>
#import <DropboxSDK/DropboxSDK.h>
#import "MBProgressHUD.h"
#import "NSObject+UINavigationController_KeyboardDismiss.h"
#import "Sharing.h"
#import "LocalizationSystem.h"
#import "StoreView_iPhone.h"

//#ifdef CN
//#import "GADBannerView.h"
//#import "GADRequest.h"
//#endif

@protocol AudioViewDelegate;
@interface AudioView_iPad : UIViewController <UINavigationControllerDelegate, UINavigationBarDelegate, UITableViewDelegate, UITableViewDataSource, UIScrollViewDelegate, UIActionSheetDelegate, MFMailComposeViewControllerDelegate, UIPopoverControllerDelegate, AudioPlayerDelegate, AudioControllerDelegate, DBRestClientDelegate>
{
    IBOutlet UILabel            *blackBgLabel;
    IBOutlet UITableView        *actionTable;
    IBOutlet UILabel            *streamNameLabel;
    IBOutlet UILabel            *timerLabel;
    IBOutlet UILabel            *infoLabel;
    IBOutlet UIImageView        *volumeSliderBG;
    IBOutlet UISlider           *progressSlider;
    IBOutlet CellAction         *cellAction;
    IBOutlet UIButton           *micButton;
    IBOutlet UIButton           *rewindButton;
    IBOutlet UIButton           *playButton;
    IBOutlet UIButton           *forwardButton;
    IBOutlet UIImageView        *screenIcon;
    IBOutlet UIView             *volumeParentView;
    IBOutlet UIView             *progressView;
    IBOutlet UIButton           *muteButton;
    IBOutlet UILabel            *muteLabel;
    IBOutlet UILabel            *onAirLabel;
    IBOutlet UILabel            *recLabel;
    IBOutlet UIImageView        *wifiIcon;
    
    UIView                      *firstLevelMeterView;
    UIView                      *secondLevelMeterView;
    UIImageView                 *greenLevel1;
    UIImageView                 *greenLevel2;
    NSMutableArray              *actionArray;
    NSString                    *header;
    NSString                    *mode;
    NSString                    *streamNameString;
    NSString                    *subStreamNameString;
    NSString                    *listenersString;
    NSString                    *infoLabelString;
    id <AudioViewDelegate>      __unsafe_unretained delegate;
    MessageView_iPad            __unsafe_unretained *messageViewController;
    NSMutableArray              *messagesArray;
    NSInteger                   messagesCounter;
    VoteView_iPad               __unsafe_unretained *voteViewController;
    NSDictionary                __unsafe_unretained *sessionSetupData;
    AudioPlayer                 *audioPlayer;
    NSString                    *soundFilePath;
    NSString                    *fileName;
    BOOL                        isPlay;
    Float32                     currentVolume;
    NSTimer                     *updateTimer;
    int                         seconds;
    AudioController             *audioController;
    NSTimer                     *timerForLevelMeter;
    NSTimer                     *checkOnAirTimer;
    NSString                    *subDir;
    BOOL                        personalHotspotMode;
    DBRestClient                *restClient;
    MBProgressHUD               *hud;
    UIPopoverController         *messagesViewPopover;
    UIPopoverController         *voteViewPopover;
    BOOL                        votingActive;
    int                         numberOfListenersCount;
    int                         recievedAnswersCount;
    Sharing                     *sharing;
    
#ifdef CN
    GADBannerView *bannerView_;
    CGPoint bannerOrigin;
#endif
}

- (void) numberOfListeners: (NSInteger) count;
- (void) connectionStatus:(BOOL) status;
- (void) updateMessages:(NSDictionary *) newMessage;
- (void) updateTable;
- (void) updateButton;
- (void) updateCurrentTime:(NSTimeInterval)currTime;
- (void) updateCurrentLevelforPlayer:(float)currLevel;
- (void) recieveUdpAudioData:(NSData *) audioData;
- (void) handlePlaybackStateChanged: (id) notification;
- (void) registerForAudioObjectNotifications;
- (void) setOnAirStatus:                    (BOOL) status withName:(NSString*) name;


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
@property (nonatomic, strong)               NSString *subStreamNameString;
@property (nonatomic, strong)               NSString *soundFilePath;
@property(nonatomic, unsafe_unretained)     id <AudioViewDelegate> delegate;
@property (nonatomic, retain)               AudioController *audioController;
@property (nonatomic, unsafe_unretained)    MessageView_iPad *messageViewController;
@property (nonatomic)                       NSInteger messagesCounter;
@property (nonatomic, unsafe_unretained)    NSDictionary *sessionSetupData;
@property (nonatomic)                       BOOL personalHotspotMode;
@property (nonatomic)                       BOOL votingActive;
@property (nonatomic)                       int recievedAnswersCount;
@property (nonatomic, unsafe_unretained)    VoteView_iPad *voteViewController;
@property (nonatomic)                       NSInteger testCounter;

@property (nonatomic, strong) IBOutlet UITextView *debugInfoView;


#ifdef CN
@property (nonatomic, retain) GADBannerView *adBanner;
- (GADRequest *)createRequest;
-(void) requestBanner;

#endif



@end

@protocol AudioViewDelegate <NSObject>

- (void)audioViewController:(AudioView_iPad *)audioViewController didAudio:(BOOL) audio;
@optional
- (void)sendUdpAudioData:(NSData *) audioData;
- (void) getOnAirStatus;
- (void) beginAudioTransfer;

@end