//
//  RootView_iPhone.h
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
//#import <iAd/iAd.h>
#import "StoreView_iPhone.h"
#import "SettingsView_iPhone.h"
#import "FirstView_iPhone.h"
#import "CellRoot.h"
#import <QuartzCore/QuartzCore.h>
#import <AudioToolbox/AudioToolbox.h>
#import "LocalizationSystem.h"

//#ifdef CN
//#import <GoogleMobileAds>
#import "GADBannerView.h"
#import "GADRequest.h"
//#endif



@interface RootView_iPhone : UIViewController <UITableViewDelegate,UINavigationBarDelegate, SettingsDelegate, FirstDelegate, GADBannerViewDelegate, UIAlertViewDelegate>
{
    IBOutlet UITableView *actionTable;
    IBOutlet CellRoot *cellRoot;
    
    IBOutlet UILabel        *timeLabel;
    IBOutlet UILabel        *dateLabel;
    IBOutlet UIView         *footerView;
    
    NSArray *actionIconArray;
    NSArray *actionArray;
    NSArray *actionCommentArray;
    NSArray *modeArray;
    
    NSDateFormatter *dateFormatter;
    NSTimer *pollingTimer;

#ifdef CN
/*
    ADBannerView *_bannerView;
    BOOL iADStatus;
*/
 GADBannerView *bannerView_;
#endif

}

- (void)settings;
#ifdef CN
@property (nonatomic, retain) GADBannerView *adBanner;
- (GADRequest *)createRequest;
-(void) requestBanner;

#endif

@end
