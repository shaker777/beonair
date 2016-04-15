//
//  RootView_iPad.h
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <AudioToolbox/AudioToolbox.h>
#import "CellRoot.h"
#import "CellSetup.h"
#import "SetupView_iPad.h"
#import "SpeakermateAppDelegate_iPad.h"
#import "LocalizationSystem.h"
//#import <iAd/iAd.h>

//#ifdef CN
#import "GADBannerView.h"
#import "GADRequest.h"
//#endif


@interface RootView_iPad : UIViewController <UITableViewDelegate,UINavigationBarDelegate, UISplitViewControllerDelegate, GADBannerViewDelegate, UIAlertViewDelegate>
{
    IBOutlet UITableView *actionTable;
    IBOutlet UITableView *setupTable;
    IBOutlet CellRoot *cellRoot;
    IBOutlet SetupView_iPad *setupView_iPad;
    
    IBOutlet UILabel        *timeLabel;
    IBOutlet UILabel        *dateLabel;
    IBOutlet UIView         *footerView;
    
    SpeakermateAppDelegate_iPad __unsafe_unretained *appDelegate;
    
    NSArray *actionIconArray;
    NSArray *actionArray;
    NSArray *actionCommentArray;
    NSArray *modeArray;
    
    int selectedRow;
    
    NSDateFormatter *dateFormatter;
    NSTimer *pollingTimer;

#ifdef CN
 /*
    ADBannerView *_bannerView;
    BOOL iADStatus;
 */ 
    GADBannerView *bannerView_;
    CGPoint bannerOrigin;

#endif
  
}

-(void) setupView;
@property (nonatomic, assign) SpeakermateAppDelegate_iPad *appDelegate;

#ifdef CN
@property (nonatomic, retain) GADBannerView *adBanner;
- (GADRequest *)createRequest;
-(void) requestBanner;
#endif


@end
