//
//  RootView_iPhone.h
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "StoreView_iPhone.h"
#import "SettingsView_iPhone.h"
#import "FirstView_iPhone.h"
#import "CellRoot.h"
#import <QuartzCore/QuartzCore.h>
#import <AudioToolbox/AudioToolbox.h>
#import "LocalizationSystem.h"



@interface RootView_iPhone : UIViewController <UITableViewDelegate,UINavigationBarDelegate, SettingsDelegate, FirstDelegate, UIAlertViewDelegate>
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



}

- (void)settings;
@property (nonatomic, strong) FirstView_iPhone *firstViewController;

@end
