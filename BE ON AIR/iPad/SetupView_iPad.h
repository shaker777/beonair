//
//  SetupView_iPad.h
//  Speakermate
//
//  Created by Alexander Troitsky on 15.04.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CellSetup.h"
#import "Connect.h"
#import "CustomHeader.h"
//#import "SettingsView_iPad.h"
#import "SavedDataView_iPad.h"
#import "AudioView_iPad.h"
#import "MessageView_iPad.h"
#import "PasswordView_iPad.h"
#import "VoteView_iPad.h"
#import "SpeakermateAppDelegate_iPad.h"
#import "NSObject+UINavigationController_KeyboardDismiss.h"
#import "CustomAlertView.h"
#import "LocalizationSystem.h"
#import "FilesView_iPad.h"
#import "SettingsViewController.h"

@interface SetupView_iPad : UIViewController <UINavigationControllerDelegate, UITableViewDelegate,UINavigationBarDelegate, UIPopoverControllerDelegate, UISplitViewControllerDelegate,UITextFieldDelegate, ConnectionDelegate,SettingsDelegate, AudioViewDelegate, MessageDelegate, PasswordViewDelegate, VoteDelegate, FilesDelegate, UIAlertViewDelegate>
{
    IBOutlet UITableView *setupTable;
    IBOutlet CellSetup *cellSetup;
    
    IBOutlet UIButton *startButton;
    IBOutlet UIView *footerView;
    IBOutlet UILabel *trialLabel;
    
    IBOutlet UIView *speakSetupHeaderView;
    IBOutlet UISegmentedControl *speakSetupSegmentedControl;
    
    SpeakermateAppDelegate_iPad *appDelegate;
    
    
    NSMutableArray *listenLiveStreamsArray;
    NSMutableArray *listenSavedStreamsArray;
    NSMutableArray *listenSavedRecordsArray;
    NSMutableArray *savedDataArray;
    
    NSArray *speakSetupArray;
    NSArray *translateSetupArray;
    NSArray *recorderSetupArray;
    NSArray *conferenceSetupArray;
    
    NSMutableDictionary *setupData;
    NSMutableDictionary *sessionSetupData;
    
    NSString *header;
    NSString *mode;
    
    NSString *streamNameString;
    NSString *subStreamNameString;
        
    BOOL needsActivityIndicator;
    
    Connect *connection;
    
    SettingsViewController *settingsView;
    AudioView_iPad *audioView;
    MessageView_iPad *messageViewController;
    PasswordView_iPad *passwordViewContriller;
    VoteView_iPad *voteViewController;

    NSInteger votingID;
    
    BOOL listenLiveLocalRecording;
    
    BOOL _beginAudioTransfer;
    
    NSString *wifiname;
}

- (IBAction) start:(id)sender;
- (IBAction) switchAction:(id)sender;

-(void) refresh;


@property (nonatomic, strong) NSString *header;
@property (nonatomic, strong) NSString *mode;

@property (nonatomic) BOOL fromFile;
@property (nonatomic,strong) NSURL *selectedFileURL;

@property (nonatomic, strong) UIPopoverController *settingsViewPopover;
@property (nonatomic, strong) Connect *connection;

@end
