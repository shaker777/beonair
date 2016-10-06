//
//  FirstView_iPhone.h
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SecondView_iPhone.h"
#import "MessageView_iPhone.h"
#import "VoteView_iPhone.h"
#import "SavedDataView_iPhone.h"
#import "Connect.h"
#import "CustomHeader.h"
#import "CellSetup.h"
#import "CustomAlertView.h"
#import "LocalizationSystem.h"
#import "StoreView_iPhone.h"
#import "FilesView_iPhone.h"
#import "MBProgressHUD.h"

@protocol FirstDelegate;
@interface FirstView_iPhone : UIViewController<UINavigationBarDelegate, UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate,SecondDelegate, ConnectionDelegate, MessageDelegate, VoteDelegate, UIApplicationDelegate, FilesDelegate, SKStoreProductViewControllerDelegate, UIAlertViewDelegate>
{
 
    id <FirstDelegate> __unsafe_unretained delegate;
    IBOutlet UIView *listenModeView;
    IBOutlet UIView *speakModeView;
    IBOutlet UIView *translateModeView;
    IBOutlet UIView *recorderModeView;
    
    IBOutlet UIView *passwordView;
    IBOutlet UITextField *passwordField;
    IBOutlet UIImageView *passwordFieldBGView;
    IBOutlet UILabel *protectedStreamLabel;
    IBOutlet UILabel *warningLabel;
    
    IBOutlet UIView *footerView;   
    IBOutlet UIButton *startButton;
    
    IBOutlet UITableView *listenSetupTable;
    IBOutlet UITableView *speakSetupTable;
    IBOutlet UITableView *translateSetupTable;
    IBOutlet UITableView *recorderSetupTable;
    
    IBOutlet CellSetup *cellSetup;
    
    IBOutlet UIView *speakSetupHeaderView;
    IBOutlet UISegmentedControl *speakSetupSegmentedControl;
    
    NSMutableArray *listenLiveStreamsArray;
    NSMutableArray *listenSavedStreamsArray;
    NSMutableArray *listenSavedRecordsArray;
    NSMutableArray *savedDataArray;
    
    NSArray *speakSetupArray;
    NSArray *translateSetupArray;
    NSArray *recorderSetupArray;
    
    NSMutableDictionary *setupData;
    NSMutableDictionary *sessionSetupData;
    
    NSString *header;
    NSString *mode;
    
    NSString *streamNameString;
    NSString *subStreamNameString;
        
    BOOL needsActivityIndicator;
    
    SecondView_iPhone *secondViewController;
    MessageView_iPhone *messageViewController;
    VoteView_iPhone *voteViewController;
    
    Connect *connection;
    
    int votingID;
    
    BOOL listenLiveLocalRecording;
    
    BOOL _beginAudioTransfer;
    
    NSString *wifiname;
    
        
}

- (IBAction) start:(id)sender;
- (IBAction) switchAction:(id)sender;


@property (nonatomic, strong) NSString *header;
@property (nonatomic, strong) NSString *mode;
@property(nonatomic, unsafe_unretained) id <FirstDelegate> delegate;
@property (nonatomic, strong) Connect *connection;

@end

@protocol FirstDelegate <NSObject>

- (void)firstViewController:(FirstView_iPhone *)firstViewController didFirst:(BOOL) first;

@end
